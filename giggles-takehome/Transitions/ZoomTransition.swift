import UIKit

class ZoomTransition: NSObject, UIViewControllerTransitioningDelegate {
  var sourceView: UIView?
  private let duration: TimeInterval = 1
  private weak var originalSourceView: UIView?
  private var originalSourceFrame: CGRect = .zero
  private var originalVideoIndex: Int = 0
  private var currentVideoIndex: Int = 0

  func setOriginalSourceView(_ view: UIView, videoIndex: Int = 0) {
    originalSourceView = view
    originalVideoIndex = videoIndex
    currentVideoIndex = videoIndex
    if let window = view.window {
      originalSourceFrame = view.convert(view.bounds, to: window)
    }
  }

  func updateCurrentVideoIndex(_ index: Int) {
    currentVideoIndex = index
  }

  func animationController(
    forPresented presented: UIViewController, presenting: UIViewController, source: UIViewController
  ) -> UIViewControllerAnimatedTransitioning? {
    return ZoomPresentAnimator(sourceView: sourceView, duration: duration)
  }

  func animationController(forDismissed dismissed: UIViewController)
    -> UIViewControllerAnimatedTransitioning?
  {
    let targetView = originalSourceView ?? sourceView
    let targetFrame = originalSourceView != nil ? originalSourceFrame : .zero
    return ZoomDismissAnimator(sourceView: targetView, targetFrame: targetFrame, duration: duration)
  }
}

class ZoomPresentAnimator: NSObject, UIViewControllerAnimatedTransitioning {
  private let sourceView: UIView?
  private let duration: TimeInterval

  init(sourceView: UIView?, duration: TimeInterval) {
    self.sourceView = sourceView
    self.duration = duration
    super.init()
  }

  func transitionDuration(using transitionContext: UIViewControllerContextTransitioning?)
    -> TimeInterval
  {
    return duration
  }

  func animateTransition(using transitionContext: UIViewControllerContextTransitioning) {
    guard let toViewController = transitionContext.viewController(forKey: .to),
      let sourceView = sourceView
    else {
      transitionContext.completeTransition(false)
      return
    }

    let containerView = transitionContext.containerView
    let finalFrame = transitionContext.finalFrame(for: toViewController)
    let sourceFrame = sourceView.convert(sourceView.bounds, to: containerView)

    let sourceSnapshot: UIView
    if let imageView = sourceView as? UIImageView, let image = imageView.image {
      let fullImageView = UIImageView(image: image)
      fullImageView.contentMode = .scaleAspectFit
      fullImageView.backgroundColor = .black
      fullImageView.frame = sourceFrame
      sourceSnapshot = fullImageView
    } else {
      sourceSnapshot = sourceView.snapshotView(afterScreenUpdates: false) ?? UIView()
      sourceSnapshot.frame = sourceFrame
    }

    toViewController.view.frame = finalFrame
    toViewController.view.alpha = 0

    containerView.addSubview(toViewController.view)
    containerView.addSubview(sourceSnapshot)
    sourceView.alpha = 0

    UIView.animate(
      withDuration: duration, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0,
      options: [.curveEaseInOut]
    ) {
      sourceSnapshot.frame = finalFrame
    } completion: { finished in
      toViewController.view.alpha = 1
      sourceSnapshot.removeFromSuperview()
      sourceView.alpha = 1
      transitionContext.completeTransition(finished)
    }
  }
}

class ZoomDismissAnimator: NSObject, UIViewControllerAnimatedTransitioning {
  private let sourceView: UIView?
  private let targetFrame: CGRect
  private let duration: TimeInterval

  init(sourceView: UIView?, targetFrame: CGRect = .zero, duration: TimeInterval) {
    self.sourceView = sourceView
    self.targetFrame = targetFrame
    self.duration = duration
    super.init()
  }

  func transitionDuration(using transitionContext: UIViewControllerContextTransitioning?)
    -> TimeInterval
  {
    return duration
  }

  func animateTransition(using transitionContext: UIViewControllerContextTransitioning) {
    guard let fromViewController = transitionContext.viewController(forKey: .from),
      let toViewController = transitionContext.viewController(forKey: .to),
      let sourceView = sourceView
    else {
      transitionContext.completeTransition(false)
      return
    }

    let containerView = transitionContext.containerView
    let fromSnapshot = fromViewController.view.snapshotView(afterScreenUpdates: false) ?? UIView()
    fromSnapshot.frame = fromViewController.view.frame

    let calculatedTargetFrame: CGRect
    if targetFrame != .zero {
      calculatedTargetFrame = containerView.convert(targetFrame, from: nil)
    } else {
      calculatedTargetFrame = sourceView.convert(sourceView.bounds, to: containerView)
    }

    containerView.addSubview(toViewController.view)
    containerView.addSubview(fromSnapshot)
    fromViewController.view.isHidden = true
    sourceView.alpha = 0

    UIView.animate(
      withDuration: duration, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0,
      options: [.curveEaseInOut]
    ) {
      fromSnapshot.frame = calculatedTargetFrame
      fromSnapshot.alpha = 0
    } completion: { finished in
      fromSnapshot.removeFromSuperview()
      sourceView.alpha = 1
      fromViewController.view.isHidden = false
      transitionContext.completeTransition(finished)
    }
  }
}
