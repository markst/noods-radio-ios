import Foundation

struct Show: Codable {
  let id: String
  let title: String
  let date: Date?
  let artworkSmall: URL?
  let artworkMedium: URL?
  let genreTags: [String]
  let mixcloud: String?
  let soundcloud: String?
  
  private enum CodingKeys : String, CodingKey {
    case id,
         title,
         date,
         artworkSmall = "artworkSm",
         artworkMedium = "artworkMd",
         genreTags = "genretag",
         mixcloud,
         soundcloud
  }

  init(from decoder: Decoder) throws {
    let values = try decoder.container(keyedBy: CodingKeys.self)
    id = try values.decode(String.self, forKey: .id)
    title = try values.decode(String.self, forKey: .title)
    date = try values.decodeIfPresent(Date.self, forKey: .date)
    artworkSmall = try? values.decodeIfPresent(URL.self, forKey: .artworkSmall)
    artworkMedium = try? values.decodeIfPresent(URL.self, forKey: .artworkMedium)
    genreTags = try values.decodeStringList(forKey: .genreTags) ?? []
    mixcloud = try values.decodeIfPresent(String.self, forKey: .mixcloud)
    soundcloud = try values.decodeIfPresent(String.self, forKey: .soundcloud)
  }

  init(id: String,
       title: String,
       date: Date?,
       artworkSmall: URL?,
       artworkMedium: URL?,
       genreTags: [String],
       mixcloud: String?,
       soundcloud: String?) {
    self.id = id
    self.title = title
    self.date = date
    self.artworkSmall = artworkSmall
    self.artworkMedium = artworkMedium
    self.genreTags = genreTags
    self.mixcloud = mixcloud
    self.soundcloud = soundcloud
  }
}
