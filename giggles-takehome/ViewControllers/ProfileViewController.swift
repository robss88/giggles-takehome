import AVFoundation
import UIKit

class ProfileViewController: UIViewController {

  private lazy var collectionView: UICollectionView = {
    let layout = createLayout()
    let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
    cv.translatesAutoresizingMaskIntoConstraints = false
    cv.backgroundColor = .systemBackground
    cv.delegate = self
    cv.dataSource = self
    cv.register(VideoGridCell.self, forCellWithReuseIdentifier: VideoGridCell.identifier)
    return cv
  }()

  private var videos: [VideoContent] = []
  private let viewModel = ProfileViewModel()
  private let imageCache = NSCache<NSString, UIImage>()
  private var currentZoomTransition: ZoomTransition?

  override func viewDidLoad() {
    super.viewDidLoad()
    setupUI()
    setupViewModel()
    loadMockData()
  }

  private func setupUI() {
    view.backgroundColor = .systemBackground
    title = "Profile"

    view.addSubview(collectionView)

    NSLayoutConstraint.activate([
      collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
      collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
    ])
  }

  private func setupViewModel() {
    viewModel.onVideosUpdated = { [weak self] videos in
      DispatchQueue.main.async {
        self?.videos = videos
        self?.collectionView.reloadData()
      }
    }
  }

  private func createLayout() -> UICollectionViewLayout {
    let itemSize = NSCollectionLayoutSize(
      widthDimension: .fractionalWidth(1.0 / 3.0),
      heightDimension: .fractionalWidth(1.0 / 3.0)
    )
    let item = NSCollectionLayoutItem(layoutSize: itemSize)
    item.contentInsets = NSDirectionalEdgeInsets(top: 1, leading: 1, bottom: 1, trailing: 1)

    let groupSize = NSCollectionLayoutSize(
      widthDimension: .fractionalWidth(1.0),
      heightDimension: .fractionalWidth(1.0 / 3.0)
    )
    let group = NSCollectionLayoutGroup.horizontal(
      layoutSize: groupSize, subitems: [item, item, item])

    let section = NSCollectionLayoutSection(group: group)
    return UICollectionViewCompositionalLayout(section: section)
  }

  private func loadMockData() {
    viewModel.loadVideos()
  }

  func getCellForVideoIndex(_ index: Int) -> UIView? {
    guard index >= 0 && index < videos.count else { return nil }

    let indexPath = IndexPath(item: index, section: 0)
    guard let cell = collectionView.cellForItem(at: indexPath) as? VideoGridCell else {
      return nil
    }

    return cell.thumbnailImageView
  }
}

extension ProfileViewController: UICollectionViewDataSource {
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
        withReuseIdentifier: VideoGridCell.identifier, for: indexPath) as? VideoGridCell
    else {
      return UICollectionViewCell()
    }

    let video = videos[indexPath.item]
    cell.configure(with: video, imageCache: imageCache)
    return cell
  }
}

extension ProfileViewController: UICollectionViewDelegate {
  func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
    let cell = collectionView.cellForItem(at: indexPath) as? VideoGridCell

    let thumbnailImages = (0..<videos.count).map { index -> UIImage? in
      let cacheKey = NSString(string: videos[index].thumbnailURL)
      return imageCache.object(forKey: cacheKey)
    }

    let fullscreenVC = FullscreenVideoViewController(
      videos: videos, initialIndex: indexPath.item, thumbnailImages: thumbnailImages)
    fullscreenVC.modalPresentationStyle = .fullScreen

    let transition = ZoomTransition()
    transition.sourceView = cell?.thumbnailImageView

    if let thumbnailView = cell?.thumbnailImageView {
      transition.setOriginalSourceView(thumbnailView, videoIndex: indexPath.item)
    }

    currentZoomTransition = transition

    fullscreenVC.setZoomTransition(transition)

    fullscreenVC.transitioningDelegate = transition

    present(fullscreenVC, animated: true)
  }
}
