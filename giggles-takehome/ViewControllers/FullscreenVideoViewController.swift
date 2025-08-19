import AVFoundation
import UIKit

class FullscreenVideoViewController: UIViewController {
  private let videos: [VideoContent]
  private var currentIndex: Int
  private let thumbnailImages: [UIImage?]

  private lazy var collectionView: UICollectionView = {
    let layout = UICollectionViewFlowLayout()
    layout.scrollDirection = .vertical
    layout.minimumLineSpacing = 0
    layout.minimumInteritemSpacing = 0

    let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
    cv.translatesAutoresizingMaskIntoConstraints = false
    cv.backgroundColor = .black
    cv.isPagingEnabled = true
    cv.showsVerticalScrollIndicator = false
    cv.delegate = self
    cv.dataSource = self
    cv.register(
      FullscreenVideoCell.self, forCellWithReuseIdentifier: FullscreenVideoCell.identifier)
    return cv
  }()

  private lazy var closeButton: UIButton = {
    let button = UIButton(type: .system)
    button.translatesAutoresizingMaskIntoConstraints = false
    button.setImage(UIImage(systemName: "xmark"), for: .normal)
    button.tintColor = .white
    button.backgroundColor = UIColor.black.withAlphaComponent(0.5)
    button.layer.cornerRadius = 20
    button.addTarget(self, action: #selector(closeButtonTapped), for: .touchUpInside)
    return button
  }()

  private let playerManager = VideoPlayerManager.shared
  private weak var zoomTransition: ZoomTransition?

  init(videos: [VideoContent], initialIndex: Int, thumbnailImages: [UIImage?] = []) {
    self.videos = videos
    self.currentIndex = initialIndex
    self.thumbnailImages = thumbnailImages
    super.init(nibName: nil, bundle: nil)
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    setupUI()
    playerManager.delegate = self
    playerManager.preloadVideos(videos)
  }

  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    view.backgroundColor = .black
    let indexPath = IndexPath(item: currentIndex, section: 0)
    collectionView.scrollToItem(at: indexPath, at: .centeredVertically, animated: false)

    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
      self?.playCurrentVideo()
    }
  }

  override func viewWillDisappear(_ animated: Bool) {
    super.viewWillDisappear(animated)
    playerManager.pauseAllPlayers()
  }

  override var prefersStatusBarHidden: Bool { true }
  override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }

  private func setupUI() {
    view.backgroundColor = .clear
    view.addSubview(collectionView)
    view.addSubview(closeButton)

    NSLayoutConstraint.activate([
      collectionView.topAnchor.constraint(equalTo: view.topAnchor),
      collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

      closeButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
      closeButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
      closeButton.widthAnchor.constraint(equalToConstant: 40),
      closeButton.heightAnchor.constraint(equalToConstant: 40),
    ])
  }

  private func playCurrentVideo() {
    guard currentIndex < videos.count else { return }
    let video = videos[currentIndex]
    guard !video.isPhoto else { return }

    let indexPath = IndexPath(item: currentIndex, section: 0)
    if let cell = collectionView.cellForItem(at: indexPath) as? FullscreenVideoCell {
      cell.startVideoPlayback()
    }
  }

  func setZoomTransition(_ transition: ZoomTransition) {
    zoomTransition = transition
  }

  @objc private func closeButtonTapped() {
    dismiss(animated: true)
  }
}

extension FullscreenVideoViewController: UICollectionViewDataSource {
  func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int)
    -> Int
  {
    return videos.count
  }

  func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath)
    -> UICollectionViewCell
  {
    guard
      let cell = collectionView.dequeueReusableCell(
        withReuseIdentifier: FullscreenVideoCell.identifier, for: indexPath) as? FullscreenVideoCell
    else {
      return UICollectionViewCell()
    }
    let thumbnailImage =
      indexPath.item < thumbnailImages.count ? thumbnailImages[indexPath.item] : nil
    cell.configure(
      with: videos[indexPath.item], playerManager: playerManager, thumbnailImage: thumbnailImage)
    return cell
  }
}

extension FullscreenVideoViewController: UICollectionViewDelegateFlowLayout {
  func collectionView(
    _ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout,
    sizeForItemAt indexPath: IndexPath
  ) -> CGSize {
    return collectionView.bounds.size
  }
}

extension FullscreenVideoViewController: UIScrollViewDelegate {
  func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
    handlePageChange(scrollView)
  }

  func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
    if !decelerate { handlePageChange(scrollView) }
  }

  private func handlePageChange(_ scrollView: UIScrollView) {
    let pageHeight = scrollView.frame.height
    let currentPage = Int(round(scrollView.contentOffset.y / pageHeight))

    if currentPage != currentIndex && currentPage >= 0 && currentPage < videos.count {
      currentIndex = currentPage
      zoomTransition?.updateCurrentVideoIndex(currentIndex)
      playCurrentVideo()
    }
  }
}

extension FullscreenVideoViewController: VideoPlayerManagerDelegate {
  func videoPlayerDidStartPlaying(_ player: AVPlayer, for video: VideoContent) {}
  func videoPlayerDidPause(_ player: AVPlayer, for video: VideoContent) {}
  func videoPlayerDidFinish(_ player: AVPlayer, for video: VideoContent) {}
  func videoPlayerDidFail(_ player: AVPlayer, for video: VideoContent, error: Error) {}
  func videoPlayerIsReady(_ player: AVPlayer, for video: VideoContent) {}

  func videoPlayerDidStartRendering(_ player: AVPlayer, for video: VideoContent) {
    let indexPath = IndexPath(item: videos.firstIndex { $0.id == video.id } ?? 0, section: 0)
    if let cell = collectionView.cellForItem(at: indexPath) as? FullscreenVideoCell {
      cell.videoDidStartRendering()
    }
  }

  func videoPlayerShouldShowPlayPauseButton(
    _ player: AVPlayer, for video: VideoContent, isPlaying: Bool
  ) {
    let indexPath = IndexPath(item: videos.firstIndex { $0.id == video.id } ?? 0, section: 0)
    if let cell = collectionView.cellForItem(at: indexPath) as? FullscreenVideoCell {
      cell.showPlayPauseButton(isPlaying: isPlaying)
    }
  }
}
