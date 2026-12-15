import UIKitPlus

/// Shared by the SwiftUI and UIKitPlus remote images, keyed by the full URL.
enum ImageCache {
  static let shared = NSCache<NSURL, UIImage>()
}

/// A UIKitPlus image view that loads from a URL and never shows another URL's image.
///
/// UIKitPlus's own loader keeps images on disk by file name only, and Noods artwork is named
/// alike (`cover-300x300.webp`), so a view briefly showed some other show's artwork.
final class RemoteUImage: UImage {
  private(set) var url: URL?
  private var task: URLSessionDataTask?

  func setURL(_ url: URL?) {
    guard url != self.url else { return }
    self.url = url
    task?.cancel()
    task = nil
    image = nil
    guard let url else { return }

    if let cached = ImageCache.shared.object(forKey: url as NSURL) {
      image = cached
      return
    }
    task = URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
      guard let data, let loaded = UIImage(data: data) else { return }
      ImageCache.shared.setObject(loaded, forKey: url as NSURL)
      DispatchQueue.main.async {
        guard let self, self.url == url else { return }
        UIView.transition(with: self, duration: 0.25, options: .transitionCrossDissolve) {
          self.image = loaded
        }
      }
    }
    task?.resume()
  }

  deinit {
    task?.cancel()
  }
}
