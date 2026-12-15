import Foundation

/// Resolves a Mixcloud page into an HLS stream through Mixcloud's GraphQL endpoint.
struct MixcloudStreamResolver {
  enum ResolverError: Error {
    case badURL
    case notFound
  }

  static let decryptionKey = "IFYOUWANTTHEARTISTSTOGETPAIDDONOTDOWNLOADFROMMIXCLOUD"

  var session: URLSession = .shared

  func streamURL(for pageURL: URL) async throws -> URL {
    let parts = pageURL.path.split(separator: "/").map(String.init)
    guard parts.count >= 2 else { throw ResolverError.badURL }

    var components = URLComponents()
    components.scheme = "https"
    components.host = "app.mixcloud.com"
    components.path = "/graphql"
    components.queryItems = [
      .init(name: "operationName", value: "CodaPlayerItem"),
      .init(name: "query", value: MixCloudQuery.cloudcastLookupQuery),
      .init(name: "variables", value: String(data: try JSONSerialization.data(withJSONObject: [
        "username": parts[0],
        "slug": parts[1]
      ], options: []), encoding: .utf8))
    ]
    guard let url = components.url else { throw ResolverError.badURL }

    let (data, _) = try await session.data(from: url)
    let cloudcast = try JSONDecoder().decode(MixCloudGraphResponse.self, from: data).data.cloudcastLookup
    guard let info = cloudcast?.streamInfo,
          let stream = (info.hlsUrl ?? info.url)?.decrypt(with: Self.decryptionKey),
          let streamURL = URL(string: stream) else {
      throw ResolverError.notFound
    }
    return streamURL
  }
}
