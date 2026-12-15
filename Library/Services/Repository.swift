import Foundation
import Moya
import RxMoya
import RxSwift

protocol NoodsRepository {
  func shows() -> Single<[Show]>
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
  func shows() -> Single<[Show]> {
    provider.rx
      .request(.shows)
      .filterSuccessfulStatusCodes()
      .map([Show].self,
           atKeyPath: "featured",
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
