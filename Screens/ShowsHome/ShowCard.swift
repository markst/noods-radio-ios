import SwiftUI

/// The UIKitPlus show card, hosted in SwiftUI at a fixed width.
struct ShowCard: UIViewRepresentable {
  let show: ShowViewModel
  let width: CGFloat

  func makeUIView(context: Context) -> ShowCardView {
    let card = ShowCardView()
    card.isUserInteractionEnabled = false
    card.clipsToBounds = true
    return card
  }

  func updateUIView(_ card: ShowCardView, context: Context) {
    configure(card)
  }

  func sizeThatFits(_ proposal: ProposedViewSize, uiView card: ShowCardView, context: Context) -> CGSize? {
    configure(card)
    let size = card.systemLayoutSizeFitting(
      CGSize(width: width, height: 0),
      withHorizontalFittingPriority: .required,
      verticalFittingPriority: .fittingSizeLevel
    )
    return CGSize(width: width, height: size.height)
  }

  private func configure(_ card: ShowCardView) {
    if card.viewModel as? ShowViewModel != show { card.viewModel = show }
    card.tags.availableWidth = width
    // Without a hard width the artwork's intrinsic size can push the card wider than its slot.
    if card.widthConstraint?.constant != width {
      card.widthConstraint?.isActive = false
      card.widthConstraint = card.widthAnchor.constraint(equalToConstant: width)
      card.widthConstraint?.isActive = true
    }
  }
}
