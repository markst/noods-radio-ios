import XCTest

@testable import NoodsRadio

@MainActor
class PlayerModelTests: XCTestCase {

  private final class StubResolver: StreamResolving {
    struct Failure: LocalizedError { var errorDescription: String? { "stub failure" } }

    var result: Result<URL, Error>
    private(set) var calls = 0

    init(_ result: Result<URL, Error>) { self.result = result }

    func streamURL(for source: PlayerItem.Source) async throws -> URL {
      calls += 1
      return try result.get()
    }
  }

  private let liveItem = PlayerItem.live(event: nil)
  private let soundcloudItem = PlayerItem(
    id: "shows/a",
    title: "A",
    subtitle: nil,
    artworkURL: nil,
    source: .soundcloud(URL(string: "https://soundcloud.com/noodsradio/a")!)
  )

  func testLoadSetsItemOnSuccess() async {
    let model = PlayerModel(resolver: StubResolver(.success(PlayerItem.liveStreamURL)))
    await model.load(liveItem)
    XCTAssertEqual(model.item, liveItem)
    XCTAssertFalse(model.isResolving)
    XCTAssertNil(model.errorMessage)
  }

  func testLoadFailureKeepsItemEmptyAndReportsError() async {
    let model = PlayerModel(resolver: StubResolver(.failure(StubResolver.Failure())))
    await model.load(soundcloudItem)
    XCTAssertNil(model.item)
    XCTAssertEqual(model.errorMessage, "stub failure")
    XCTAssertFalse(model.isResolving)
  }

  func testLoadingTheCurrentItemTogglesInsteadOfResolvingAgain() async {
    let resolver = StubResolver(.success(PlayerItem.liveStreamURL))
    let model = PlayerModel(resolver: resolver)
    await model.load(liveItem)
    await model.load(liveItem)
    XCTAssertEqual(model.item, liveItem)
    XCTAssertEqual(resolver.calls, 1)
  }

  func testRefreshLiveUpdatesMetadataWithoutResolvingAgain() async {
    let resolver = StubResolver(.success(PlayerItem.liveStreamURL))
    let model = PlayerModel(resolver: resolver)
    await model.load(liveItem)

    let event = ScheduleEvent(title: "Show", start: Date(), end: Date(), image: nil, description: nil)
    model.refreshLive(.live(event: event))

    XCTAssertEqual(model.item?.title, "Show")
    XCTAssertEqual(resolver.calls, 1)

    // Loading the refreshed item again toggles rather than restarting the stream.
    await model.load(.live(event: event))
    XCTAssertEqual(resolver.calls, 1)
  }

  func testRefreshLiveIgnoresOnDemandItems() async {
    let model = PlayerModel(resolver: StubResolver(.success(URL(string: "https://example.com/a.m3u8")!)))
    await model.load(soundcloudItem)
    model.refreshLive(.live(event: nil))
    XCTAssertEqual(model.item, soundcloudItem)
  }
}
