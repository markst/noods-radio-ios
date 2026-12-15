import Foundation

/// A SoundCloud OAuth session from the panel's `refresh.json`.
struct SoundcloudToken: Decodable, Equatable {
  let id: String
  let accessToken: String
  /// The panel sends `yyyy-MM-dd HH:mm:ss` in UTC.
  let expiresAt: Date?

  private enum CodingKeys: String, CodingKey {
    case id, accessToken, expiresAt
  }

  init(id: String, accessToken: String, expiresAt: Date?) {
    self.id = id
    self.accessToken = accessToken
    self.expiresAt = expiresAt
  }

  init(from decoder: Decoder) throws {
    let values = try decoder.container(keyedBy: CodingKeys.self)
    id = try values.decode(String.self, forKey: .id)
    accessToken = try values.decode(String.self, forKey: .accessToken)
    let string = try values.decodeIfPresent(String.self, forKey: .expiresAt)
    expiresAt = string.flatMap { Self.formatter.date(from: $0) }
  }

  private static let formatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = TimeZone(identifier: "UTC")
    formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
    return formatter
  }()
}
