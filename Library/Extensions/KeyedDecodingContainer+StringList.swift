import Foundation

extension KeyedDecodingContainer {
  /// Kirby tag fields arrive as `["a","b"]`, `{"1":"a","2":"b"}` or `"a, b"`.
  func decodeStringList(forKey key: Key) throws -> [String]? {
    if let array = try? decodeIfPresent([String].self, forKey: key) { return array }
    if let dict = try? decodeIfPresent([String: String].self, forKey: key) {
      return dict.sorted { (Int($0.key) ?? .max) < (Int($1.key) ?? .max) }.map(\.value)
    }
    guard let string = try decodeIfPresent(String.self, forKey: key) else { return nil }
    return string.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
  }
}
