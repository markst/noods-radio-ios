import XCTest
import RxBlocking
import Moya

@testable import NoodsRadio

class RepositoryTests: XCTestCase {

  var repository: NoodsRepository = Repository(
    provider: .init(stubClosure: MoyaProvider.neverStub)
  )

  override func setUpWithError() throws {

  }

  override func tearDownWithError() throws {

  }

  func testShowsFeedOnline() throws {
    let feed = try repository
      .showsFeed()
      .debug()
      .toBlocking()
      .first()

    XCTAssertFalse(feed?.latest.isEmpty ?? true)
    XCTAssertFalse(feed?.featured.isEmpty ?? true)
  }

  func testCollectionsOnline() throws {
    let collections = try repository
      .collections()
      .toBlocking()
      .first()

    XCTAssertFalse(collections?.isEmpty ?? true)
    XCTAssertTrue(collections?.contains { $0.type == "series" } ?? false)
    XCTAssertTrue(collections?.contains { $0.type == "takeover" } ?? false)
  }

  func testPromotedResidentsOnline() throws {
    let residents = try repository
      .residents()
      .toBlocking()
      .first()

    XCTAssertFalse(residents?.isEmpty ?? true)
  }

  func testShowDetailOnline() throws {
    let showDetail = try repository
      .showDetail(id: "shows/through-the-years-ethio-jazz-special-w-the-grey-area-20th-march-22")
      .debug()
      .toBlocking()
      .first()

    XCTAssertNotNil(showDetail)
    XCTAssertEqual(showDetail?.title, "Through The Years - Ethio Jazz special w/ The Grey Area")
  }

  func testShowDetailOnline404() throws {
    let showDetail = repository
      .showDetail(id: "shows/through-the-years-ethio-jazz-special-w-the-grey-area-20th-march-21")
      .debug()
      .toBlocking()

    XCTAssertThrowsError(try showDetail.first())
  }

  func testShowDetailEmptyTracklist() throws {
    let showDetail = try repository
      .showDetail(id: "shows/rain-world-21st-march-22")
      .debug()
      .toBlocking()
      .first()

    XCTAssertNil(showDetail?.tracklist)
  }

  func testSoundcloudTokenOnline() throws {
    let token = try repository
      .soundcloudToken(sessionId: "pdkebc27ogdrhbbkggspk7mkic")
      .toBlocking()
      .first()

    XCTAssertEqual(token?.id, "pdkebc27ogdrhbbkggspk7mkic")
    XCTAssertFalse(token?.accessToken.isEmpty ?? true)
  }

  func testShowsFeedOnlinePerformance() throws {
    self.measure {
      try? testShowsFeedOnline()
    }
  }

  func testShowDetailOnlinePerformance() throws {
    self.measure {
      try? testShowDetailOnline()
    }
  }
}
