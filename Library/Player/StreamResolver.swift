import Foundation

protocol StreamResolving {
  func streamURL(for source: PlayerItem.Source) async throws -> URL
}

struct StreamResolver: StreamResolving {
  var mixcloud = MixcloudStreamResolver()
  var soundcloud = SoundcloudStreamResolver()

  func streamURL(for source: PlayerItem.Source) async throws -> URL {
    switch source {
    case .mixcloud(let url):
      return try await mixcloud.streamURL(for: url)
    case .soundcloud(let url):
      return try await soundcloud.streamURL(for: url)
    case .live(let url):
      return url
    }
  }
}
