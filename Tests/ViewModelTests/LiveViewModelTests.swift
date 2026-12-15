import XCTest
import RxSwift

@testable import NoodsRadio

@MainActor
class LiveViewModelTests: XCTestCase {

  private struct ScheduleRepository: NoodsRepository {
    let events: [ScheduleEvent]
    func showsFeed() -> Single<ShowsFeed> { .never() }
    func collections() -> Single<[ShowCollection]> { .never() }
    func residents() -> Single<[ResidentSummary]> { .never() }
    func showDetail(id: String) -> Single<ShowDetail> { .never() }
    func schedule() -> Single<[ScheduleEvent]> { .just(events) }
    func soundcloudToken(sessionId: String) -> Single<SoundcloudToken> { .never() }
  }

  // 2026-12-11 UTC
  private static let eight = Date(timeIntervalSince1970: 1796976000)
  private let first = ScheduleEvent(title: "First", start: eight, end: eight + 3600, image: nil, description: nil)
  private let second = ScheduleEvent(title: "Second", start: eight + 3600, end: eight + 7200, image: nil, description: nil)

  func testCurrentEventIsTheOneOnAir() {
    let events = [first, second]
    XCTAssertEqual(LiveViewModel.current(in: events, at: Self.eight + 1800), first)
    XCTAssertNil(LiveViewModel.current(in: events, at: Self.eight + 3 * 3600))
  }

  func testCurrentEventEndIsExclusive() {
    XCTAssertEqual(LiveViewModel.current(in: [first, second], at: Self.eight + 3600), second)
  }

  func testRefreshPublishesTheCurrentEvent() async {
    let now = Self.eight + 1800
    let viewModel = LiveViewModel(repository: ScheduleRepository(events: [first, second]), now: { now })
    await viewModel.refresh()
    XCTAssertEqual(viewModel.event, first)
    XCTAssertFalse(viewModel.isLoading)
  }
}
