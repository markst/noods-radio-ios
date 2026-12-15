import Foundation
import RxSwift

@MainActor
final class ScheduleViewModel: ObservableObject {
  struct Day: Identifiable, Equatable {
    let start: Date
    let events: [ScheduleEvent]
    var id: Date { start }
  }

  @Published private(set) var days: [Day] = []
  @Published var selectedDay: Date?
  @Published private(set) var isLoading = false
  @Published private(set) var errorMessage: String?

  private let repository: NoodsRepository
  private let calendar: Calendar
  private let now: () -> Date

  init(repository: NoodsRepository, calendar: Calendar = .current, now: @escaping () -> Date = Date.init) {
    self.repository = repository
    self.calendar = calendar
    self.now = now
  }

  var selectedEvents: [ScheduleEvent] {
    days.first { $0.start == selectedDay }?.events ?? []
  }

  func refresh() async {
    isLoading = true
    defer { isLoading = false }
    do {
      let events = try await repository.schedule().value
      days = Self.days(from: events, today: now(), calendar: calendar)
      if selectedDay == nil || !days.contains(where: { $0.start == selectedDay }) {
        selectedDay = days.first?.start
      }
      errorMessage = nil
    } catch {
      errorMessage = error.localizedDescription
    }
  }

  func isOnAir(_ event: ScheduleEvent) -> Bool {
    event.start <= now() && now() < event.end
  }

  /// Events grouped by the day they start, from today onwards, at most a week.
  nonisolated static func days(from events: [ScheduleEvent], today: Date, calendar: Calendar) -> [Day] {
    let startOfToday = calendar.startOfDay(for: today)
    let grouped = Dictionary(grouping: events) { calendar.startOfDay(for: $0.start) }
    return grouped
      .filter { $0.key >= startOfToday }
      .sorted { $0.key < $1.key }
      .prefix(7)
      .map { Day(start: $0.key, events: $0.value.sorted { $0.start < $1.start }) }
  }
}
