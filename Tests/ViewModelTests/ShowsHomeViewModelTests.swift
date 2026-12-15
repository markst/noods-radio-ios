import XCTest
import RxSwift

@testable import NoodsRadio

@MainActor
class ShowsHomeViewModelTests: XCTestCase {

  private struct HomeRepository: NoodsRepository {
    var feed: Single<ShowsFeed>
    var collectionList: Single<[ShowCollection]>
    var residentList: Single<[ResidentSummary]> = .just([])

    func showsFeed() -> Single<ShowsFeed> { feed }
    func collections() -> Single<[ShowCollection]> { collectionList }
    func residents() -> Single<[ResidentSummary]> { residentList }
    func showDetail(id: String) -> Single<ShowDetail> { .never() }
    func schedule() -> Single<[ScheduleEvent]> { .never() }
    func soundcloudToken(sessionId: String) -> Single<SoundcloudToken> { .never() }
  }

  private func collection(_ id: String, type: String) -> ShowCollection {
    ShowCollection(id: id, title: id, type: type, date: nil, artwork: nil, shows: [])
  }

  func testRowsFillFromEachSource() async {
    let viewModel = ShowsHomeViewModel(repository: HomeRepository(
      feed: .just(ShowsFeed(featured: [Show.mock], latest: [Show.mock, Show.mock])),
      collectionList: .just([collection("a", type: "series"), collection("b", type: "takeover"), collection("c", type: "series")]),
      residentList: .just([ResidentSummary(id: "r", title: "R", image: nil)])
    ))
    await viewModel.refresh()

    XCTAssertEqual(viewModel.latest.count, 2)
    XCTAssertEqual(viewModel.featured.count, 1)
    XCTAssertEqual(viewModel.series.map(\.id), ["a", "c"])
    XCTAssertEqual(viewModel.takeovers.map(\.id), ["b"])
    XCTAssertEqual(viewModel.residents.count, 1)
    XCTAssertNil(viewModel.errorMessage)
    XCTAssertFalse(viewModel.isLoading)
  }

  func testOneFailingSourceKeepsTheOtherRows() async {
    struct Failure: Error {}
    let viewModel = ShowsHomeViewModel(repository: HomeRepository(
      feed: .just(ShowsFeed(featured: [], latest: [Show.mock])),
      collectionList: .error(Failure())
    ))
    await viewModel.refresh()

    XCTAssertEqual(viewModel.latest.count, 1)
    XCTAssertTrue(viewModel.series.isEmpty)
    XCTAssertNotNil(viewModel.errorMessage)
    XCTAssertFalse(viewModel.isEmpty)
  }
}
