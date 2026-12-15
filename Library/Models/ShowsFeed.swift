import Foundation

/// `shows.json`: the editors' picks, and the newest shows.
struct ShowsFeed: Decodable {
  let featured: [Show]
  let latest: [Show]

  init(featured: [Show], latest: [Show]) {
    self.featured = featured
    self.latest = latest
  }
}
