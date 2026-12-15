import Foundation
import RxSwift

@MainActor
final class LiveViewModel: ObservableObject {
  @Published private(set) var event: ScheduleEvent?
  @Published private(set) var isLoading = false
  @Published private(set) var errorMessage: String?

  private let repository: NoodsRepository
  private let now: () -> Date

  init(repository: NoodsRepository, now: @escaping () -> Date = Date.init) {
    self.repository = repository
    self.now = now
  }

  func refresh() async {
    isLoading = true
    defer { isLoading = false }
    do {
      let events = try await repository.schedule().value
      event = Self.current(in: events, at: now())
      errorMessage = nil
    } catch {
      errorMessage = error.localizedDescription
    }
  }

  /// The event on air at `date`. An event's end is exclusive, so back-to-back shows don't overlap.
  nonisolated static func current(in events: [ScheduleEvent], at date: Date) -> ScheduleEvent? {
    events.first { $0.start <= date && date < $0.end }
  }
}
