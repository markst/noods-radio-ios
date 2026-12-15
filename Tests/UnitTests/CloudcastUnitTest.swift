import XCTest
import Alamofire

@testable import NoodsRadio

class CloudcastUnitTest: XCTestCase {

  private func assertPlayableHLS(_ url: URL, file: StaticString = #filePath, line: UInt = #line) async {
    XCTAssertEqual(url.pathExtension, "m3u8", file: file, line: line)
    let response = await AF
      .request(url)
      .validate(statusCode: 200..<300)
      .serializingData()
      .response
    XCTAssertNil(response.error, file: file, line: line)
  }

  func testMixcloudResolvesPlayableHLS() async throws {
    let url = try await MixcloudStreamResolver().streamURL(
      for: URL(string: "https://www.mixcloud.com/NoodsRadio/through-the-years-ethio-jazz-special-w-the-grey-area-20th-march-22/")!
    )
    await assertPlayableHLS(url)
  }

  func testMixcloudBadURLThrows() async {
    do {
      _ = try await MixcloudStreamResolver().streamURL(for: URL(string: "https://www.mixcloud.com/")!)
      XCTFail("Expected `badURL`")
    } catch {
      XCTAssertEqual(error as? MixcloudStreamResolver.ResolverError, .badURL)
    }
  }

  func testSoundcloudResolvesPlayableHLS() async throws {
    let url = try await SoundcloudStreamResolver().streamURL(
      for: URL(string: "https://soundcloud.com/noodsradio/tia-cousins-9th-december-26")!
    )
    await assertPlayableHLS(url)
  }

  func testSoundcloudMissingTrackThrows() async {
    do {
      _ = try await SoundcloudStreamResolver().streamURL(
        for: URL(string: "https://soundcloud.com/noodsradio/does-not-exist-xyz")!
      )
      XCTFail("Expected a resolver failure")
    } catch let failure as SoundcloudStreamResolver.Failure {
      XCTAssertTrue(failure.message.hasPrefix("Could not extract a stream"), failure.message)
    } catch {
      XCTFail("Unexpected error \(error)")
    }
  }

  func testLivePassesThrough() async throws {
    let url = try await StreamResolver().streamURL(for: .live(PlayerItem.liveStreamURL))
    XCTAssertEqual(url, PlayerItem.liveStreamURL)
  }
}
