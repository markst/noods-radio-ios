import Foundation
import Moya

enum PanelApi {
  case home
  case shows
  case collections
  case donate
  case info
  case residents
  case schedule
  case refresh(sessionId: String)
  case featured(page: Int)
  case show(id: String)
}

extension PanelApi: TargetType {
  var baseURL: URL {
    URL(string: "https://panel.noodsradio.com")!
  }
  
  var path: String {
    switch self {
    case .shows:
      return "shows.json"
    case .home:
      return "home.json"
    case .collections:
      return "collections.json"
    case .donate:
      return "donate.json"
    case .info:
      return "info.json"
    case .residents:
      return "residents.json"
    case .schedule:
      return "shows-schedule.json"
    case .refresh:
      return "refresh.json"
    case .featured(let page):
      return "shows/featured.json/page:\(page)"
    case .show(let id):
      return "\(id).json"
    }
  }
  
  var method: Moya.Method {
    switch self {
    case .home, .shows, .collections, .donate, .info, .residents, .schedule, .refresh, .featured, .show:
      return .get
    }
  }
  
  var task: Task {
    switch self {
    case .refresh(let sessionId):
      return .requestParameters(parameters: ["session_id": sessionId], encoding: URLEncoding.queryString)
    case .home, .shows, .collections, .donate, .info, .residents, .schedule, .featured, .show:
      return .requestPlain
    }
  }
  
  var headers: [String : String]? {
    switch self {
    case .home, .shows, .collections, .donate, .info, .residents, .schedule, .refresh, .featured, .show:
      return ["Content-type": "application/json"]
    }
  }
}

extension PanelApi {
  var sampleData: Data {
    switch self {
    case .shows:
      return Bundle.main
        .url(forResource: "Sample/shows", withExtension: "json")
        .map({ try! Data(contentsOf: $0) }) ?? Data()
    case .show(let id):
      return Bundle.main
        .url(forResource: "Sample/\(id)", withExtension: "json")
        .map({ try! Data(contentsOf: $0) }) ?? Data()
    default:
      return Data()
    }
  }
}
