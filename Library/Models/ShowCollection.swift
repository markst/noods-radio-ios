import Foundation

/// A series or takeover from `collections.json`.
struct ShowCollection: Decodable, Identifiable, Equatable {
  let id: String
  let title: String
  let type: String?
  let date: Date?
  let artwork: URL?
  let shows: [Show]

  private enum CodingKeys: String, CodingKey {
    case id, title, date, shows, srcset
    case type = "collectionType"
    case artwork = "artworkSm"
  }

  init(id: String, title: String, type: String?, date: Date?, artwork: URL?, shows: [Show]) {
    self.id = id
    self.title = title
    self.type = type
    self.date = date
    self.artwork = artwork
    self.shows = shows
  }

  init(from decoder: Decoder) throws {
    let values = try decoder.container(keyedBy: CodingKeys.self)
    id = try values.decode(String.self, forKey: .id)
    title = try values.decode(String.self, forKey: .title)
    type = try values.decodeIfPresent(String.self, forKey: .type)
    // Unlike shows, collections date as `MM.dd.yy`.
    date = (try? values.decodeIfPresent(String.self, forKey: .date)).flatMap { Self.formatter.date(from: $0) }
    // `artworkSm` is 100px; `srcset` lists sharper sizes.
    let srcset = try? values.decodeIfPresent(String.self, forKey: .srcset)
    artwork = Self.largestImage(in: srcset) ?? (try? values.decodeIfPresent(URL.self, forKey: .artwork))
    shows = try values.decodeIfPresent([Show].self, forKey: .shows) ?? []
  }

  /// The widest candidate of an HTML `srcset` ("url 285w, url 570w").
  static func largestImage(in srcset: String?) -> URL? {
    srcset?
      .split(separator: ",")
      .compactMap { candidate -> (Int, URL)? in
        let parts = candidate.split(separator: " ", omittingEmptySubsequences: true)
        guard parts.count == 2, parts[1].hasSuffix("w"), let width = Int(parts[1].dropLast()),
              let url = URL(string: String(parts[0])) else { return nil }
        return (width, url)
      }
      .max { $0.0 < $1.0 }?
      .1
  }

  static func == (lhs: ShowCollection, rhs: ShowCollection) -> Bool { lhs.id == rhs.id }

  private static let formatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = TimeZone(identifier: "UTC")
    formatter.dateFormat = "MM.dd.yy"
    return formatter
  }()
}
