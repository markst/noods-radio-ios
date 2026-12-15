import Foundation
import RxSwift

/// The Shows tab: rows of shows, collections and residents, each loaded independently.
@MainActor
final class ShowsHomeViewModel: ObservableObject {
  @Published private(set) var latest: [ShowViewModel] = []
  @Published private(set) var featured: [ShowViewModel] = []
  @Published private(set) var series: [ShowCollection] = []
  @Published private(set) var takeovers: [ShowCollection] = []
  @Published private(set) var residents: [ResidentSummary] = []
  @Published private(set) var isLoading = false
  @Published private(set) var errorMessage: String?

  private let repository: NoodsRepository
  let onSelect: (ShowViewModel) -> Void

  init(repository: NoodsRepository, onSelect: @escaping (ShowViewModel) -> Void = { _ in }) {
    self.repository = repository
    self.onSelect = onSelect
  }

  var isEmpty: Bool {
    latest.isEmpty && featured.isEmpty && series.isEmpty && takeovers.isEmpty && residents.isEmpty
  }

  func refresh() async {
    isLoading = true
    errorMessage = nil
    async let feed: Void = loadFeed()
    async let collections: Void = loadCollections()
    async let residents: Void = loadResidents()
    _ = await (feed, collections, residents)
    isLoading = false
  }

  private func loadFeed() async {
    do {
      let feed = try await repository.showsFeed().value
      latest = feed.latest.map(ShowViewModel.init)
      featured = feed.featured.map(ShowViewModel.init)
    } catch {
      errorMessage = error.localizedDescription
    }
  }

  private func loadCollections() async {
    do {
      let collections = try await repository.collections().value
      series = collections.filter { $0.type == "series" }
      takeovers = collections.filter { $0.type == "takeover" }
    } catch {
      errorMessage = error.localizedDescription
    }
  }

  private func loadResidents() async {
    do {
      residents = try await repository.residents().value
    } catch {
      errorMessage = error.localizedDescription
    }
  }
}
