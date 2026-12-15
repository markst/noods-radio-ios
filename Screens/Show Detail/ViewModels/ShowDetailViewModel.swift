import RxRelay
import RxSwift
import RxSwiftUtilities
import Foundation

protocol ShowDetailProtocol {
  var refresh: PublishRelay<Void> { get }
  var activityIndicator: ActivityIndicator { get }

  func showDetail() -> Observable<ShowViewModel>
  func play(_ item: PlayerItem)
}

struct ShowDetailViewModel: ShowDetailProtocol {

  let refresh = PublishRelay<Void>()
  let activityIndicator = ActivityIndicator()

  // MARK: - Privates
  private let repository: NoodsRepository
  private let identity: String
  private let onPlay: (PlayerItem) -> Void

  // MARK: - Init

  init(identity: String, repository: NoodsRepository, onPlay: @escaping (PlayerItem) -> Void = { _ in }) {
    self.identity = identity
    self.repository = repository
    self.onPlay = onPlay
  }

  // MARK: - Functions

  func showDetail() -> Observable<ShowViewModel> {
    repository
      .showDetail(id: identity)
      .trackActivity(activityIndicator)
      .map(ShowViewModel.init)
  }

  func play(_ item: PlayerItem) {
    onPlay(item)
  }
}
