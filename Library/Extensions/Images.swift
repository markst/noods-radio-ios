import UIKit.UIImage

extension UIImage {
  static var play: UIImage? { UIImage(named: "noods-play") }

  /// The play triangle at a given height, so it can be sized to the circle it sits in.
  static func play(height: CGFloat) -> UIImage? {
    guard let play else { return nil }
    let size = CGSize(width: play.size.width * height / play.size.height, height: height)
    return UIGraphicsImageRenderer(size: size).image { _ in play.draw(in: CGRect(origin: .zero, size: size)) }
  }
}
