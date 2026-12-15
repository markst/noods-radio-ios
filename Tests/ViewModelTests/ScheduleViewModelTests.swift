import XCTest

@testable import NoodsRadio

class ScheduleViewModelTests: XCTestCase {
  private var utc: Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "UTC")!
    return calendar
  }

  // 2026-12-11 08:00 UTC
  private let eight = Date(timeIntervalSince1970: 1796976000)

  private func event(_ title: String, at start: Date) -> ScheduleEvent {
    ScheduleEvent(title: title, start: start, end: start + 3600, image: nil, description: nil)
  }

  func testDaysAreGroupedSortedAndStartAtToday() {
    let yesterday = event("Old", at: eight - 86400)
    let later = event("B", at: eight + 3600)
    let first = event("A", at: eight)
    let tomorrow = event("C", at: eight + 86400)

    let days = ScheduleViewModel.days(from: [tomorrow, later, yesterday, first], today: eight + 7200, calendar: utc)

    XCTAssertEqual(days.count, 2)
    XCTAssertEqual(days[0].events.map(\.title), ["A", "B"])
    XCTAssertEqual(days[1].events.map(\.title), ["C"])
  }

  func testAtMostAWeekOfDays() {
    let events = (0..<10).map { event("E\($0)", at: eight + Double($0) * 86400) }
    XCTAssertEqual(ScheduleViewModel.days(from: events, today: eight, calendar: utc).count, 7)
  }
}
