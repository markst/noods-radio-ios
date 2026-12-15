import RxSwift

struct MockRepository: NoodsRepository {
  func showsFeed() -> Single<ShowsFeed> {
    .just(ShowsFeed(featured: [Show.mock], latest: [Show.mock]))
  }
  func collections() -> Single<[ShowCollection]> {
    .just([])
  }
  func residents() -> Single<[ResidentSummary]> {
    .just([])
  }
  func showDetail(id: String) -> Single<ShowDetail> {
    .just(ShowDetail.mock)
  }
  func schedule() -> Single<[ScheduleEvent]> {
    .just([])
  }
  func soundcloudToken(sessionId: String) -> Single<SoundcloudToken> {
    .just(SoundcloudToken(id: sessionId, accessToken: "token", expiresAt: nil))
  }
}
