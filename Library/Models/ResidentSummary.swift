import Foundation

/// A promoted resident from `residents.json`.
struct ResidentSummary: Decodable, Identifiable, Equatable {
  let id: String
  let title: String
  let image: URL?

  init(id: String, title: String, image: URL?) {
    self.id = id
    self.title = title
    self.image = image
  }

  init(from decoder: Decoder) throws {
    let values = try decoder.container(keyedBy: CodingKeys.self)
    id = try values.decode(String.self, forKey: .id)
    title = try values.decode(String.self, forKey: .title)
    image = try? values.decodeIfPresent(URL.self, forKey: .image)
  }

  private enum CodingKeys: String, CodingKey { case id, title, image }
}
