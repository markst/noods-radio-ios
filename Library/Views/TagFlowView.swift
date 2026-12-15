import UIKitPlus

/// Genre tags that wrap onto as many lines as the width needs.
final class TagFlowView: UView {
  var genres: [String] = [] {
    didSet {
      guard genres != oldValue else { return }
      tags.forEach { $0.removeFromSuperview() }
      tags = genres.map(GenreTagView.init)
      tags.forEach {
        $0.translatesAutoresizingMaskIntoConstraints = true
        addSubview($0)
      }
      invalidateIntrinsicContentSize()
      setNeedsLayout()
    }
  }

  /// The width to wrap at before the view has been laid out.
  var availableWidth: CGFloat? {
    didSet {
      guard availableWidth != oldValue else { return }
      invalidateIntrinsicContentSize()
    }
  }

  private var tags: [GenreTagView] = []
  private let spacing: CGFloat = 4
  private var lastHeight: CGFloat = 0

  override var intrinsicContentSize: CGSize {
    CGSize(width: UIView.noIntrinsicMetric, height: flow(width: availableWidth ?? bounds.width, place: false))
  }

  override func layoutSubviews() {
    super.layoutSubviews()
    let height = flow(width: bounds.width, place: true)
    if height != lastHeight {
      lastHeight = height
      invalidateIntrinsicContentSize()
    }
  }

  /// Lays the tags out left to right, wrapping at `width`. Returns the total height.
  @discardableResult
  private func flow(width: CGFloat, place: Bool) -> CGFloat {
    var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0
    for tag in tags {
      let size = tag.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize)
      if x > 0, x + size.width > width {
        x = 0
        y += rowHeight + spacing
        rowHeight = 0
      }
      if place { tag.frame = CGRect(origin: CGPoint(x: x, y: y), size: size) }
      x += size.width + spacing
      rowHeight = max(rowHeight, size.height)
    }
    return tags.isEmpty ? 0 : y + rowHeight
  }
}
