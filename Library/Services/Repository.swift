import Foundation
import Moya
import RxMoya
import RxSwift

protocol NoodsRepository {
  func showsFeed() -> Single<ShowsFeed>
  func collections() -> Single<[ShowCollection]>
  func residents() -> Single<[ResidentSummary]>
  func showDetail(id: String) -> Single<ShowDetail>
  func schedule() -> Single<[ScheduleEvent]>
  func soundcloudToken(sessionId: String) -> Single<SoundcloudToken>
}

struct Repository {
  let provider: MoyaProvider<PanelApi>
  
  init(provider: MoyaProvider<PanelApi> = .init(
    stubClosure: MoyaProvider.neverStub,
    plugins: [
      NetworkLoggerPlugin(configuration: .init(logOptions: .errorResponseBody))
    ])) {
      self.provider = provider
    }
}

extension Repository: NoodsRepository {
  func showsFeed() -> Single<ShowsFeed> {
    provider.rx
      .request(.shows)
      .filterSuccessfulStatusCodes()
      .map(ShowsFeed.self,
           using: JSONDecoder.default,
           failsOnEmptyData: false
      )
  }

  func collections() -> Single<[ShowCollection]> {
    provider.rx
      .request(.collections)
      .filterSuccessfulStatusCodes()
      .map([String: ShowCollection].self,
           atKeyPath: "collections",
           using: JSONDecoder.default,
           failsOnEmptyData: false
      )
      .map { $0.values.sorted { ($0.date ?? .distantPast) > ($1.date ?? .distantPast) } }
  }

  func residents() -> Single<[ResidentSummary]> {
    provider.rx
      .request(.residents)
      .filterSuccessfulStatusCodes()
      .map([ResidentSummary].self,
           atKeyPath: "promotedResidents",
           using: JSONDecoder.default,
           failsOnEmptyData: false
      )
  }

  func showDetail(id: String) -> Single<ShowDetail> {
    provider.rx
      .request(.show(id: id))
      .filterSuccessfulStatusCodes()
      .map(ShowDetail.self,
           using: JSONDecoder.default,
           failsOnEmptyData: false
      )
  }
}

extension Repository {
  func schedule() -> Single<[ScheduleEvent]> {
    provider.rx
      .request(.schedule)
      .filterSuccessfulStatusCodes()
      .map([String: [ScheduleEvent]?].self,
           using: JSONDecoder.iso8601,
           failsOnEmptyData: false
      )
      .map { $0.values.compactMap { $0 }.flatMap { $0 }.sorted { $0.start < $1.start } }
  }
}

extension Repository {
  /// The panel keeps a SoundCloud session; this fetches its current access token.
  func soundcloudToken(sessionId: String) -> Single<SoundcloudToken> {
    provider.rx
      .request(.refresh(sessionId: sessionId))
      .filterSuccessfulStatusCodes()
      .map(SoundcloudToken.self, using: JSONDecoder.default, failsOnEmptyData: false)
  }
}

/// Callers that ask for the schedule while a request is already in flight share that request.
/// Nothing is kept once it completes, so the next call fetches again.
final class SharedScheduleRepository: NoodsRepository {
  private let base: NoodsRepository
  private lazy var sharedSchedule = base.schedule().asObservable().share(replay: 1, scope: .whileConnected)

  init(_ base: NoodsRepository) {
    self.base = base
  }

  func showsFeed() -> Single<ShowsFeed> { base.showsFeed() }
  func collections() -> Single<[ShowCollection]> { base.collections() }
  func residents() -> Single<[ResidentSummary]> { base.residents() }
  func showDetail(id: String) -> Single<ShowDetail> { base.showDetail(id: id) }
  func soundcloudToken(sessionId: String) -> Single<SoundcloudToken> { base.soundcloudToken(sessionId: sessionId) }
  func schedule() -> Single<[ScheduleEvent]> { sharedSchedule.asSingle() }
}
