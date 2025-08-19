import AVFoundation
import UIKit

class FullscreenVideoCell: UICollectionViewCell {
  static let identifier = "FullscreenVideoCell"

  private lazy var playerView: UIView = {
    let view = UIView()
    view.translatesAutoresizingMaskIntoConstraints = false
    view.backgroundColor = .clear
    return view
  }()

  private lazy var photoImageView: UIImageView = {
    let imageView = UIImageView()
    imageView.translatesAutoresizingMaskIntoConstraints = false
    imageView.contentMode = .scaleAspectFit
    imageView.backgroundColor = .clear
    imageView.isHidden = true
    return imageView
  }()

  private lazy var videoThumbnailImageView: UIImageView = {
    let imageView = UIImageView()
    imageView.translatesAutoresizingMaskIntoConstraints = false
    imageView.contentMode = .scaleAspectFit
    imageView.backgroundColor = .clear
    imageView.isHidden = true
    return imageView
  }()

  private lazy var descriptionLabel: UILabel = {
    let label = UILabel()
    label.translatesAutoresizingMaskIntoConstraints = false
    label.textColor = .white
    label.font = .systemFont(ofSize: 16, weight: .medium)
    label.numberOfLines = 0
    label.textAlignment = .left
    return label
  }()

  private lazy var hashtagLabel: UILabel = {
    let label = UILabel()
    label.translatesAutoresizingMaskIntoConstraints = false
    label.textColor = .systemBlue
    label.font = .systemFont(ofSize: 14, weight: .medium)
    return label
  }()

  private lazy var viewsLabel: UILabel = {
    let label = UILabel()
    label.translatesAutoresizingMaskIntoConstraints = false
    label.textColor = .lightGray
    label.font = .systemFont(ofSize: 14, weight: .regular)
    return label
  }()

  private lazy var playPauseButton: UIButton = {
    let button = UIButton(type: .system)
    button.translatesAutoresizingMaskIntoConstraints = false
    button.setImage(UIImage(systemName: "pause.fill"), for: .normal)
    button.tintColor = .white
    button.backgroundColor = UIColor.black.withAlphaComponent(0.5)
    button.layer.cornerRadius = 25
    button.isHidden = true
    button.addTarget(self, action: #selector(playPauseButtonTapped), for: .touchUpInside)
    return button
  }()

  private lazy var loadingSpinner: UIActivityIndicatorView = {
    let spinner = UIActivityIndicatorView(style: .large)
    spinner.translatesAutoresizingMaskIntoConstraints = false
    spinner.color = .white
    spinner.hidesWhenStopped = true
    return spinner
  }()

  private var playerLayer: AVPlayerLayer?
  private var currentVideo: VideoContent?
  private var playerManager: VideoPlayerManager?
  private var hidePlayPauseButtonTimer: Timer?

  override init(frame: CGRect) {
    super.init(frame: frame)
    setupUI()
    let tapGesture = UITapGestureRecognizer(target: self, action: #selector(viewTapped))
    contentView.addGestureRecognizer(tapGesture)
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  private func setupUI() {
    [
      playerView, photoImageView, videoThumbnailImageView, descriptionLabel, hashtagLabel,
      viewsLabel, playPauseButton, loadingSpinner,
    ].forEach {
      contentView.addSubview($0)
    }

    NSLayoutConstraint.activate([
      playerView.topAnchor.constraint(equalTo: contentView.topAnchor),
      playerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
      playerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
      playerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

      photoImageView.topAnchor.constraint(equalTo: contentView.topAnchor),
      photoImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
      photoImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
      photoImageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

      videoThumbnailImageView.topAnchor.constraint(equalTo: contentView.topAnchor),
      videoThumbnailImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
      videoThumbnailImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
      videoThumbnailImageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

      descriptionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
      descriptionLabel.trailingAnchor.constraint(
        equalTo: contentView.trailingAnchor, constant: -20),
      descriptionLabel.bottomAnchor.constraint(equalTo: hashtagLabel.topAnchor, constant: -8),

      hashtagLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
      hashtagLabel.bottomAnchor.constraint(equalTo: viewsLabel.topAnchor, constant: -4),

      viewsLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
      viewsLabel.bottomAnchor.constraint(
        equalTo: contentView.safeAreaLayoutGuide.bottomAnchor, constant: -20),

      playPauseButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
      playPauseButton.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
      playPauseButton.widthAnchor.constraint(equalToConstant: 50),
      playPauseButton.heightAnchor.constraint(equalToConstant: 50),

      loadingSpinner.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
      loadingSpinner.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
    ])
  }

  func configure(
    with video: VideoContent, playerManager: VideoPlayerManager, thumbnailImage: UIImage? = nil
  ) {
    self.currentVideo = video
    self.playerManager = playerManager

    playerLayer?.removeFromSuperlayer()
    playerLayer = nil
    photoImageView.isHidden = true
    //    videoThumbnailImageView.isHidden = true
    playerView.isHidden = true
    playPauseButton.isHidden = true
    loadingSpinner.stopAnimating()

    descriptionLabel.text = video.postDescription.isEmpty ? " " : video.postDescription
    hashtagLabel.text = video.hashtag.isEmpty ? " " : video.hashtag
    viewsLabel.text = formatViews(video.views)

    if video.isPhoto {
      photoImageView.isHidden = false
      loadImage(from: video.media)
    } else {
      playerView.isHidden = false
      loadingSpinner.startAnimating()
      videoThumbnailImageView.isHidden = false
      videoThumbnailImageView.contentMode = .scaleAspectFit

      // Use pre-loaded thumbnail if available, otherwise load from network
      if let thumbnail = thumbnailImage {
        videoThumbnailImageView.image = thumbnail
      } else {
        loadThumbnailImage(from: video.thumbnailURL)
      }
    }
  }

  func startVideoPlayback() {
    guard let video = currentVideo, !video.isPhoto else { return }
    if let player = playerManager?.playVideo(video) {
      setupPlayerLayer(with: player)
    }
  }

  func pauseVideoPlayback() {
    guard let video = currentVideo, let manager = playerManager else { return }
    if let player = manager.getPlayer(for: video) {
      player.pause()
    }
  }

  func videoDidStartRendering() {
    loadingSpinner.stopAnimating()
    self.videoThumbnailImageView.isHidden = true

    //    UIView.animate(withDuration: 0.2) {
    //      self.videoThumbnailImageView.alpha = 0
    //    } completion: { _ in
    //      self.videoThumbnailImageView.isHidden = true
    //      self.videoThumbnailImageView.alpha = 1
    //    }
  }

  func showPlayPauseButton(isPlaying: Bool) {
    playPauseButton.isHidden = false
    let imageName = isPlaying ? "pause.fill" : "play.fill"
    playPauseButton.setImage(UIImage(systemName: imageName), for: .normal)

    hidePlayPauseButtonTimer?.invalidate()
    hidePlayPauseButtonTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: false) {
      [weak self] _ in
      UIView.animate(withDuration: 0.3) {
        self?.playPauseButton.isHidden = true
      }
    }
  }

  private func setupPlayerLayer(with player: AVPlayer) {
    playerLayer?.removeFromSuperlayer()
    let newPlayerLayer = AVPlayerLayer(player: player)
    let layerFrame = playerView.bounds.isEmpty ? contentView.bounds : playerView.bounds
    newPlayerLayer.frame = layerFrame
    newPlayerLayer.videoGravity = .resizeAspect
    newPlayerLayer.backgroundColor = UIColor.black.cgColor
    newPlayerLayer.isHidden = false
    playerView.layer.addSublayer(newPlayerLayer)
    self.playerLayer = newPlayerLayer

    contentView.bringSubviewToFront(videoThumbnailImageView)
    contentView.bringSubviewToFront(loadingSpinner)
    contentView.bringSubviewToFront(descriptionLabel)
    contentView.bringSubviewToFront(hashtagLabel)
    contentView.bringSubviewToFront(viewsLabel)
    contentView.bringSubviewToFront(playPauseButton)

    setNeedsLayout()
    layoutIfNeeded()
  }

  private func loadImage(from urlString: String) {
    guard let url = URL(string: urlString) else { return }
    URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
      guard let self = self, let data = data, let image = UIImage(data: data), error == nil else {
        return
      }
      DispatchQueue.main.async {
        self.photoImageView.image = image
      }
    }.resume()
  }

  private func loadThumbnailImage(from urlString: String) {
    guard let url = URL(string: urlString) else { return }
    URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
      guard let self = self, let data = data, let image = UIImage(data: data), error == nil else {
        return
      }
      DispatchQueue.main.async {
        self.videoThumbnailImageView.image = image
      }
    }.resume()
  }

  private func formatViews(_ views: Int) -> String {
    switch views {
    case 0..<1000: return "\(views) views"
    case 1000..<1_000_000: return String(format: "%.1fK views", Double(views) / 1000.0)
    default: return String(format: "%.1fM views", Double(views) / 1000000.0)
    }
  }

  override func layoutSubviews() {
    super.layoutSubviews()
    if let playerLayer = playerLayer {
      let newFrame = playerView.bounds
      if !newFrame.isEmpty && newFrame != playerLayer.frame {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        playerLayer.frame = newFrame
        CATransaction.commit()
      }
    }
  }

  override func prepareForReuse() {
    super.prepareForReuse()
    loadingSpinner.stopAnimating()
    playerLayer?.isHidden = true
    playerLayer?.removeFromSuperlayer()
    playerLayer = nil
    currentVideo = nil
    playerManager = nil
    photoImageView.image = nil
    videoThumbnailImageView.image = nil
    videoThumbnailImageView.isHidden = false
    videoThumbnailImageView.alpha = 1
    hidePlayPauseButtonTimer?.invalidate()
  }

  @objc private func viewTapped() {
    guard let video = currentVideo, !video.isPhoto, let manager = playerManager else { return }
    manager.requestPlayPauseButtonDisplay(for: video)
  }

  @objc private func playPauseButtonTapped() {
    guard let video = currentVideo, let manager = playerManager else { return }
    guard let player = manager.getPlayer(for: video) else { return }

    if player.rate > 0 {
      player.pause()
    } else {
      player.play()
    }
    manager.requestPlayPauseButtonDisplay(for: video)
  }
}
