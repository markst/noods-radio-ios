import Combine
import Foundation
import StreamPlayer

/// The single owner of the app's `MediaPlayController`. Touch it from the main thread only.
final class PlayerModel: ObservableObject {
  @Published private(set) var item: PlayerItem?
  @Published private(set) var state: StreamPlayerState = .stopped
  @Published private(set) var progress: StreamPlayer.Progress?
  @Published private(set) var isResolving = false
  @Published private(set) var errorMessage: String?

  private let controller: MediaPlayController
  private let resolver: StreamResolving
  private var cancellables = Set<AnyCancellable>()
  private var resolveTask: Task<Void, Never>?

  // MARK: - Init

  init(controller: MediaPlayController = MediaPlayController(),
       resolver: StreamResolving = StreamResolver()) {
    self.controller = controller
    self.resolver = resolver

    controller.state
      .receive(on: DispatchQueue.main)
      .sink { [weak self] in self?.state = $0 }
      .store(in: &cancellables)

    controller.playProgress
      .receive(on: DispatchQueue.main)
      .sink { [weak self] progress in
        guard let self, self.item?.isLive == false else { return }
        self.progress = progress
      }
      .store(in: &cancellables)

    controller.errorPublisher
      .receive(on: DispatchQueue.main)
      .sink { [weak self] in self?.errorMessage = $0.localizedDescription }
      .store(in: &cancellables)
  }

  // MARK: - Playback

  /// Replaces any resolution still in flight.
  func play(_ item: PlayerItem) {
    resolveTask?.cancel()
    isResolving = false
    resolveTask = Task { @MainActor [weak self] in
      await self?.load(item)
    }
  }

  @MainActor
  func load(_ item: PlayerItem) async {
    if item == self.item {
      controller.togglePlaying()
      return
    }

    isResolving = true
    errorMessage = nil
    do {
      let url = try await resolver.streamURL(for: item.source)
      guard !Task.isCancelled else { return }
      self.item = item
      progress = nil
      controller.play(
        url: url,
        title: item.title,
        artist: item.subtitle,
        artworkURL: item.artworkURL,
        isLive: item.isLive
      )
      isResolving = false
    } catch {
      guard !Task.isCancelled else { return }
      errorMessage = error.localizedDescription
      isResolving = false
    }
  }

  /// The schedule can arrive after the stream started, or the show can change while it plays:
  /// update what's shown without restarting the stream.
  func refreshLive(_ live: PlayerItem) {
    guard let current = item, current.isLive, live.isLive, current != live else { return }
    item = live
    let info = live.artworkURL.map { NowPlayingInfo(title: live.title, artist: live.subtitle, artworkURL: $0) }
      ?? NowPlayingInfo(title: live.title, artist: live.subtitle)
    info.isLive = true
    controller.updateNowPlaying(info)
  }

  func togglePlaying() {
    controller.togglePlaying()
  }

  func skip(_ seconds: Double) {
    controller.skip(seconds)
  }

  func seek(to seconds: TimeInterval) {
    controller.seek(position: seconds)
  }
}
