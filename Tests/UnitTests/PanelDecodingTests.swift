import XCTest

@testable import NoodsRadio

class PanelDecodingTests: XCTestCase {

  private func show(genretag: String, extra: String = "") -> Data {
    """
    {"id":"shows/a","title":"A","date":"11.12.26","artworkSm":"https://example.com/a-25x25.webp",
     "genretag":\(genretag)\(extra)}
    """.data(using: .utf8)!
  }

  func testShowGenreTagDictionaryIsOrderedByKey() throws {
    let show = try JSONDecoder.default.decode(Show.self, from: show(genretag: #"{"2":"Acid","1":"Cosmic"}"#))
    XCTAssertEqual(show.genreTags, ["Cosmic", "Acid"])
  }

  func testShowPrefersMediumArtwork() throws {
    let show = try JSONDecoder.default.decode(
      Show.self,
      from: show(genretag: #"["House"]"#, extra: #","artworkMd":"https://example.com/a-300x300.webp""#)
    )
    XCTAssertEqual(show.genreTags, ["House"])
    XCTAssertNotNil(show.artworkMedium)
    XCTAssertEqual(ShowViewModel(show: show).image, show.artworkMedium)
  }

  func testShowDetailDecodesWithDictionaryTagsAndEmptyLinks() throws {
    let json = """
    {"title":"T","slug":"shows/t","date":"11.12.26","artisttag":["X"],"genretags":["Soundtrack"],
     "tracklist":"","mixcloud":"","soundcloud":"https://soundcloud.com/noodsradio/t",
     "similarshows":[{"id":"shows/b","title":"B","date":"10.12.26","artworkSm":"https://example.com/b.webp",
                      "genretag":{"1":"Cosmic"},"mixcloud":"","soundcloud":""}]}
    """.data(using: .utf8)!
    let detail = try JSONDecoder.default.decode(ShowDetail.self, from: json)
    XCTAssertEqual(detail.similarShows?.first?.genreTags, ["Cosmic"])

    let viewModel = ShowViewModel(show: detail)
    XCTAssertNil(viewModel.mixcloud)
    XCTAssertEqual(viewModel.soundcloud?.host, "soundcloud.com")
  }

  func testScheduleDecodesIgnoringNullDays() throws {
    let json = """
    {"monday":[{"title":"A","start":"2026-12-11T08:00:00+00:00","end":"2026-12-11T09:00:00+00:00",
                "image":null,"description":null}],"tuesday":null}
    """.data(using: .utf8)!
    let schedule = try JSONDecoder.iso8601.decode([String: [ScheduleEvent]?].self, from: json)
    let events = schedule.values.compactMap { $0 }.flatMap { $0 }
    XCTAssertEqual(events.count, 1)
    XCTAssertEqual(events.first?.start, Date(timeIntervalSince1970: 1796976000))
  }

  func testSoundcloudTokenDecodesUTCExpiry() throws {
    let json = #"{"id":"abc","accessToken":"tok","expiresAt":"2026-12-13 20:05:49"}"#.data(using: .utf8)!
    let token = try JSONDecoder.default.decode(SoundcloudToken.self, from: json)
    XCTAssertEqual(token.accessToken, "tok")
    XCTAssertEqual(token.expiresAt, Date(timeIntervalSince1970: 1797192349))
  }

  func testCollectionsDecodeAsMapAndSortNewestFirst() throws {
    let json = """
    {"collections":{
      "collections/old":{"id":"collections/old","title":"Old","collectionType":"takeover","date":"05.01.24","artworkSm":"https://example.com/o.webp","shows":[]},
      "collections/new":{"id":"collections/new","title":"New","collectionType":"series","date":"10.29.26","artworkSm":"https://example.com/n.webp",
        "shows":[{"id":"shows/a","title":"A","date":"29.10.26","artworkSm":"https://example.com/a.webp","genretag":{"1":"Talk"},"mixcloud":""}]}}}
    """.data(using: .utf8)!
    let map = try JSONDecoder.default.decode([String: ShowCollection].self, from: json, keyPath: "collections")
    let sorted = map.values.sorted { ($0.date ?? .distantPast) > ($1.date ?? .distantPast) }
    XCTAssertEqual(sorted.map(\.title), ["New", "Old"])
    XCTAssertEqual(sorted[0].type, "series")
    XCTAssertEqual(sorted[0].shows.first?.genreTags, ["Talk"])
  }

  func testShowsFeedDecodesBothLists() throws {
    let item = #"{"id":"shows/a","title":"A","date":"11.12.26","artworkSm":"https://example.com/a.webp","genretag":["House"]}"#
    let json = #"{"title":"Shows","featured":[\#(item)],"latest":[\#(item),\#(item)]}"#.data(using: .utf8)!
    let feed = try JSONDecoder.default.decode(ShowsFeed.self, from: json)
    XCTAssertEqual(feed.featured.count, 1)
    XCTAssertEqual(feed.latest.count, 2)
  }

  func testLargestSrcsetImageWins() {
    let srcset = "https://e.com/a-285x.webp 285w, https://e.com/a-570x.webp 570w, https://e.com/a-100x.webp 100w"
    XCTAssertEqual(ShowCollection.largestImage(in: srcset)?.lastPathComponent, "a-570x.webp")
    XCTAssertNil(ShowCollection.largestImage(in: nil))
  }
}
