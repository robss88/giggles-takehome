import AVFoundation
import UIKit

protocol VideoPlayerManagerDelegate: AnyObject {
  func videoPlayerDidStartPlaying(_ player: AVPlayer, for video: VideoContent)
  func videoPlayerDidPause(_ player: AVPlayer, for video: VideoContent)
  func videoPlayerDidFinish(_ player: AVPlayer, for video: VideoContent)
  func videoPlayerDidFail(_ player: AVPlayer, for video: VideoContent, error: Error)
  func videoPlayerDidStartRendering(_ player: AVPlayer, for video: VideoContent)
  func videoPlayerIsReady(_ player: AVPlayer, for video: VideoContent)
  func videoPlayerShouldShowPlayPauseButton(
    _ player: AVPlayer, for video: VideoContent, isPlaying: Bool)
}

class VideoPlayerManager: NSObject {
  weak var delegate: VideoPlayerManagerDelegate?

  private var players: [String: AVPlayer] = [:]
  private var observers: [String: Any] = [:]
  private var videoContent: [String: VideoContent] = [:]
  private var timeObservers: [String: Any] = [:]
  private var buttonHideTimers: [String: Timer] = [:]

  private let preloadQueue = DispatchQueue(label: "video.preload", qos: .userInitiated)

  static let shared = VideoPlayerManager()
  private override init() { super.init() }

  func getPlayer(for video: VideoContent) -> AVPlayer? {
    let key = video.id
    if let player = players[key] { return player }
    return createPlayer(for: video)
  }

  func pauseAllPlayers() {
    players.values.forEach { $0.pause() }
  }

  func preloadVideos(_ videos: [VideoContent]) {
    videos.filter { !$0.isPhoto }.forEach { video in
      preloadQueue.async { [weak self] in
        _ = self?.createPlayer(for: video)
      }
    }
  }

  func playVideo(_ video: VideoContent) -> AVPlayer? {
    let key = video.id
    videoContent[key] = video
    guard let player = getPlayer(for: video) else { return nil }

    pauseAllPlayers()
    setupRenderingDetection(for: player, video: video)
    player.seek(to: .zero)
    player.play()
    return player
  }

  func requestPlayPauseButtonDisplay(for video: VideoContent) {
    let key = video.id
    guard let player = getPlayer(for: video) else { return }

    let isPlaying = player.rate > 0
    delegate?.videoPlayerShouldShowPlayPauseButton(player, for: video, isPlaying: isPlaying)

    buttonHideTimers[key]?.invalidate()
    buttonHideTimers[key] = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: false) {
      [weak self] _ in
      self?.buttonHideTimers.removeValue(forKey: key)
    }
  }

  func cleanupPlayer(for videoID: String) {
    if let observer = observers[videoID] {
      NotificationCenter.default.removeObserver(observer)
      observers.removeValue(forKey: videoID)
    }
    if let timeObserver = timeObservers[videoID] {
      players[videoID]?.removeTimeObserver(timeObserver)
      timeObservers.removeValue(forKey: videoID)
    }
    buttonHideTimers[videoID]?.invalidate()
    buttonHideTimers.removeValue(forKey: videoID)

    if let player = players[videoID] {
      player.pause()
      player.replaceCurrentItem(with: nil)
      players.removeValue(forKey: videoID)
    }
    videoContent.removeValue(forKey: videoID)
  }

  private func createPlayer(for video: VideoContent) -> AVPlayer? {
    let key = video.id
    guard let url = URL(string: video.videoURL) else { return nil }

    let player = AVPlayer(url: url)
    player.automaticallyWaitsToMinimizeStalling = false
    player.preventsDisplaySleepDuringVideoPlayback = true

    players[key] = player
    videoContent[key] = video
    setupPlayerObservers(for: player, videoID: key)
    delegate?.videoPlayerIsReady(player, for: video)
    return player
  }

  private func setupRenderingDetection(for player: AVPlayer, video: VideoContent) {
    let key = video.id
    if let observer = timeObservers[key] {
      player.removeTimeObserver(observer)
    }

    let interval = CMTime(seconds: 0.1, preferredTimescale: 10)
    let timeObserver = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) {
      [weak self, weak player, key] time in
      guard let self = self, let player = player, let video = self.videoContent[key] else { return }

        if player.currentItem?.status == .readyToPlay && player.rate > 0 && time.seconds > 0.1 {
        self.delegate?.videoPlayerDidStartRendering(player, for: video)
        if let observer = self.timeObservers[key] {
          player.removeTimeObserver(observer)
          self.timeObservers.removeValue(forKey: key)
        }
      }
    }
    timeObservers[key] = timeObserver
  }

  private func setupPlayerObservers(for player: AVPlayer, videoID: String) {
    guard let video = videoContent[videoID] else { return }

    let observer = NotificationCenter.default.addObserver(
      forName: .AVPlayerItemDidPlayToEndTime, object: player.currentItem, queue: .main
    ) { [weak self] _ in
      if let video = self?.videoContent[videoID] {
        self?.delegate?.videoPlayerDidFinish(player, for: video)
      }
    }
    observers[videoID] = observer

    NotificationCenter.default.addObserver(
      forName: .AVPlayerItemFailedToPlayToEndTime, object: player.currentItem, queue: .main
    ) { [weak self] notification in
      if let error = notification.userInfo?[AVPlayerItemFailedToPlayToEndTimeErrorKey] as? Error,
        let video = self?.videoContent[videoID]
      {
        self?.delegate?.videoPlayerDidFail(player, for: video, error: error)
      }
    }

    player.addObserver(self, forKeyPath: "rate", options: [.new, .old], context: nil)
  }

  override func observeValue(
    forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey: Any]?,
    context: UnsafeMutableRawPointer?
  ) {
    if keyPath == "rate", let player = object as? AVPlayer {
      let videoID = players.first { $0.value === player }?.key
      DispatchQueue.main.async { [weak self] in
        guard let self = self, let videoID = videoID, let video = self.videoContent[videoID] else {
          return
        }
        if player.rate > 0 {
          self.delegate?.videoPlayerDidStartPlaying(player, for: video)
        } else {
          self.delegate?.videoPlayerDidPause(player, for: video)
        }
      }
    }
  }

  deinit {
    players.values.forEach { $0.removeObserver(self, forKeyPath: "rate") }
    observers.values.forEach { NotificationCenter.default.removeObserver($0) }
  }
}
