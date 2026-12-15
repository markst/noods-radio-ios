import Foundation

/// Resolves a SoundCloud track page into an HLS stream with the public stream-resolver service.
struct SoundcloudStreamResolver {
  struct Failure: LocalizedError {
    let message: String
    var errorDescription: String? { message }
  }

  private struct Response: Decodable {
    let stream_url: URL
  }

  static let endpoint = URL(string: "https://nts-stream-resolver.vercel.app/api/resolve")!

  var session: URLSession = .shared

  func request(for pageURL: URL) -> URLRequest {
    var components = URLComponents(url: Self.endpoint, resolvingAgainstBaseURL: false)!
    // `&` and `+` are legal in a query, so `URLComponents` leaves them alone; escape them or the link's own query is cut off.
    var allowed = CharacterSet.urlQueryAllowed
    allowed.remove(charactersIn: "&+=#")
    let value = pageURL.absoluteString.addingPercentEncoding(withAllowedCharacters: allowed) ?? pageURL.absoluteString
    components.percentEncodedQuery = "url=\(value)"
    var request = URLRequest(url: components.url!)
    request.timeoutInterval = 40
    return request
  }

  func streamURL(for pageURL: URL) async throws -> URL {
    let (data, response) = try await session.data(for: request(for: pageURL))
    guard (response as? HTTPURLResponse)?.statusCode == 200 else {
      let message = (try? JSONDecoder().decode([String: String].self, from: data))?["error"]
      throw Failure(message: message ?? "Could not play this SoundCloud track")
    }
    return try JSONDecoder().decode(Response.self, from: data).stream_url
  }
}
