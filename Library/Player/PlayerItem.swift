import Foundation

/// Something the app can play, and where to resolve its stream from.
struct PlayerItem: Equatable {
  enum Source: Equatable {
    case mixcloud(URL)
    case soundcloud(URL)
    case live(URL)
  }

  let id: String
  let title: String
  let subtitle: String?
  let artworkURL: URL?
  let source: Source

  var isLive: Bool {
    if case .live = source { return true }
    return false
  }

  static let liveStreamURL = URL(string: "https://noods-radio.radiocult.fm/stream")!

  static func live(event: ScheduleEvent?) -> PlayerItem {
    PlayerItem(
      id: "live",
      title: event?.title ?? "Noods Radio",
      subtitle: event?.timeRange,
      artworkURL: event?.imageURL,
      source: .live(liveStreamURL)
    )
  }
}

extension ShowViewModel {
  /// Mixcloud first; SoundCloud when the show isn't on Mixcloud.
  var playerItem: PlayerItem? {
    guard let source = mixcloud.map(PlayerItem.Source.mixcloud)
            ?? soundcloud.map(PlayerItem.Source.soundcloud) else { return nil }
    return PlayerItem(
      id: identity,
      title: title,
      subtitle: date,
      artworkURL: image,
      source: source
    )
  }
}
