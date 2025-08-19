import UIKit

class VideoGridCell: UICollectionViewCell {

  static let identifier = "VideoGridCell"

  var thumbnailImageView: UIImageView = {
    let imageView = UIImageView()
    imageView.translatesAutoresizingMaskIntoConstraints = false
    imageView.contentMode = .scaleAspectFill
    imageView.clipsToBounds = true
    imageView.backgroundColor = .systemGray5
    return imageView
  }()

  private lazy var playIndicator: UIImageView = {
    let imageView = UIImageView()
    imageView.translatesAutoresizingMaskIntoConstraints = false
    imageView.image = UIImage(systemName: "play.fill")
    imageView.tintColor = .white
    imageView.alpha = 0.8
    imageView.isHidden = true
    return imageView
  }()

  private lazy var viewsLabel: UILabel = {
    let label = UILabel()
    label.translatesAutoresizingMaskIntoConstraints = false
    label.font = .systemFont(ofSize: 12, weight: .medium)
    label.textColor = .white
    label.textAlignment = .right
    label.backgroundColor = UIColor.black.withAlphaComponent(0.3)
    label.layer.cornerRadius = 4
    label.clipsToBounds = true
    return label
  }()

  private var currentImageTask: URLSessionDataTask?

  override init(frame: CGRect) {
    super.init(frame: frame)
    setupUI()
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  private func setupUI() {
    contentView.addSubview(thumbnailImageView)
    contentView.addSubview(playIndicator)
    contentView.addSubview(viewsLabel)

    NSLayoutConstraint.activate([
      thumbnailImageView.topAnchor.constraint(equalTo: contentView.topAnchor),
      thumbnailImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
      thumbnailImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
      thumbnailImageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

      playIndicator.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
      playIndicator.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
      playIndicator.widthAnchor.constraint(equalToConstant: 24),
      playIndicator.heightAnchor.constraint(equalToConstant: 24),

      viewsLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),
      viewsLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4),
      viewsLabel.heightAnchor.constraint(equalToConstant: 20),
      viewsLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 30),
    ])
  }

  func configure(with video: VideoContent, imageCache: NSCache<NSString, UIImage>) {

    currentImageTask?.cancel()

    thumbnailImageView.image = nil
    playIndicator.isHidden = video.isPhoto

    let viewsText = formatViews(video.views)
    viewsLabel.text = viewsText

    loadThumbnail(from: video.thumbnailURL, cache: imageCache)
  }

  override func prepareForReuse() {
    super.prepareForReuse()
    currentImageTask?.cancel()
    currentImageTask = nil
    thumbnailImageView.image = nil
    playIndicator.isHidden = true
    viewsLabel.text = nil
  }

  private func loadThumbnail(from urlString: String, cache: NSCache<NSString, UIImage>) {
    let cacheKey = NSString(string: urlString)

    if let cachedImage = cache.object(forKey: cacheKey) {
      thumbnailImageView.image = cachedImage
      return
    }

    guard let url = URL(string: urlString) else { return }

    currentImageTask = URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
      guard let self = self,
        let data = data,
        let image = UIImage(data: data),
        error == nil
      else { return }

      cache.setObject(image, forKey: cacheKey)

      DispatchQueue.main.async {
        self.thumbnailImageView.image = image
      }
    }

    currentImageTask?.resume()
  }

  private func formatViews(_ views: Int) -> String {
    switch views {
    case 0..<1000:
      return "\(views)"
    case 1000..<1_000_000:
      let thousands = Double(views) / 1000.0
      return String(format: "%.1fK", thousands)
    default:
      let millions = Double(views) / 1000000.0
      return String(format: "%.1fM", millions)
    }
  }
}
