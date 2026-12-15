import UIKitPlus

/// Owns the Shows tab's UIKit navigation: the list, and a pushed detail screen.
@MainActor
final class ShowsCoordinator {
  let navigationController = NavigationController()
    .style(.color(.white))
    .tint(.black)
    .hideNavigationBar()
    .statusBarStyle(.light)

  private let repository: NoodsRepository
  private let play: (PlayerItem) -> Void

  init(repository: NoodsRepository, play: @escaping (PlayerItem) -> Void) {
    self.repository = repository
    self.play = play
  }

  func start() {
    let viewController = ShowsHomeViewController(
      viewModel: ShowsHomeViewModel(
        repository: repository,
        onSelect: { [weak self] in self?.showDetail($0) }
      )
    )
    navigationController.pushViewController(viewController, animated: false)
  }

  private func showDetail(_ show: ShowViewModel) {
    let viewController = ShowDetailViewController(
      viewModel: .init(identity: show.identity, repository: repository, onPlay: play)
    )
    viewController.detailView.show = show
    navigationController.pushViewController(viewController, animated: true)
  }
}
