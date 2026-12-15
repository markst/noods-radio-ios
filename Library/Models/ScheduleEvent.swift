import Foundation

struct ScheduleEvent: Decodable, Equatable {
  let title: String
  let start: Date
  let end: Date
  let image: String?
  let description: String?

  var imageURL: URL? { image.flatMap(URL.init(string:)) }

  /// `HH:mm – HH:mm` in the user's time zone.
  var timeRange: String {
    let formatter = DateFormatter()
    formatter.dateFormat = "HH:mm"
    return "\(formatter.string(from: start)) – \(formatter.string(from: end))"
  }

  init(title: String, start: Date, end: Date, image: String?, description: String?) {
    self.title = title
    self.start = start
    self.end = end
    self.image = image
    self.description = description
  }
}
