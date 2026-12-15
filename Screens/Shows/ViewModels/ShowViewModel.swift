import Foundation

protocol ShowCellOutput { // ViewModelPressible
  var title: String { get }
  var image: URL? { get }
  var date: String { get }
  var genres: [String] { get }
}

protocol ShowDetailViewOutput: ShowCellOutput {
  var descriptio: NSAttributedString? { get }
  var tracklist: NSAttributedString? { get }
  var mixcloud: URL? { get }
  var soundcloud: URL? { get }
  var playerItem: PlayerItem? { get }
}

extension ShowViewModel: ShowCellOutput & ShowDetailViewOutput { }

struct ShowViewModel: Equatable, Identifiable {
  let identity: String
  var id: String { identity }
  let title: String
  let image: URL?
  let date: String
  let genres: [String]

  // Show detail:
  let descriptio: NSAttributedString?
  let tracklist: NSAttributedString?
  let mixcloud: URL?
  let soundcloud: URL?

  // MARK: - Init

  init(show: Show) {
    self.identity = show.id
    self.title = show.title
    self.date = show.date?.form() ?? ""
    self.image = show.artworkMedium ?? show.artworkSmall
    self.genres = show.genreTags.map({ $0.uppercased() })

    self.descriptio = nil
    self.tracklist = nil
    self.mixcloud = nil
    self.soundcloud = nil
  }

  init(show: ShowDetail) {
    self.identity = show.slug
    self.title = show.title ?? ""
    self.date = show.date?.form() ?? ""
    self.image = try? (show.artworkMedium ?? show.artworkSmall)?.asURL()
    self.genres = show.genreTags?.map({ $0.uppercased() }) ?? []

    self.descriptio = show.descriptio?.attributedString ?? .init(string: "")
    self.tracklist = show.tracklist?.attributedString ?? .init(string: "")
    self.mixcloud = Self.url(from: show.mixcloud)
    self.soundcloud = Self.url(from: show.soundcloud)
  }

  /// The panel uses `""` for "not on this service".
  private static func url(from string: String?) -> URL? {
    guard let string, !string.isEmpty else { return nil }
    return URL(string: string)
  }
}
