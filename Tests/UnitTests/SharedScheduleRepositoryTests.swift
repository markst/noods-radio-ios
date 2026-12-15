import XCTest
import RxSwift

@testable import NoodsRadio

class SharedScheduleRepositoryTests: XCTestCase {

  private final class CountingRepository: NoodsRepository {
    private(set) var requests = 0
    var pending: PublishSubject<[ScheduleEvent]>?

    func showsFeed() -> Single<ShowsFeed> { .never() }
    func collections() -> Single<[ShowCollection]> { .never() }
    func residents() -> Single<[ResidentSummary]> { .never() }
    func showDetail(id: String) -> Single<ShowDetail> { .never() }
    func soundcloudToken(sessionId: String) -> Single<SoundcloudToken> { .never() }
    func schedule() -> Single<[ScheduleEvent]> {
      Observable<[ScheduleEvent]>.deferred { [self] in
        requests += 1
        let subject = PublishSubject<[ScheduleEvent]>()
        pending = subject
        return subject.take(1)
      }.asSingle()
    }
  }

  func testConcurrentCallsShareOneRequestAndLaterCallsFetchAgain() {
    let base = CountingRepository()
    let repository = SharedScheduleRepository(base)
    var results: [Int] = []
    let bag = DisposeBag()

    repository.schedule().subscribe(onSuccess: { results.append($0.count) }).disposed(by: bag)
    repository.schedule().subscribe(onSuccess: { results.append($0.count) }).disposed(by: bag)
    XCTAssertEqual(base.requests, 1)

    let event = ScheduleEvent(title: "A", start: Date(), end: Date(), image: nil, description: nil)
    base.pending?.onNext([event])
    XCTAssertEqual(results, [1, 1])

    repository.schedule().subscribe(onSuccess: { _ in }).disposed(by: bag)
    XCTAssertEqual(base.requests, 2)
  }
}
