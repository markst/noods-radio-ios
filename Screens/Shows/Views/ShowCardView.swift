import UIKitPlus

/// A show's artwork, title, date and genre tags.
final class ShowCardView: UView {

  @UState var viewModel: ShowCellOutput?

  let tags = TagFlowView()
  private let artwork = RemoteUImage(nil)

  /// Set by the host to pin the card's width.
  var widthConstraint: NSLayoutConstraint?

  override func buildView() {
    super.buildView()

    $viewModel.listen { [weak self] (new: ShowCellOutput?) in
      self?.tags.genres = new?.genres ?? []
      self?.artwork.setURL(new?.image)
    }

    body {
      UVStack {
        artwork
          .background(.gray)
          .aspectRatio()
          .compressionResistance(y: .required)
          .mode(.scaleAspectFill)
          .corners(4, [])
          .masksToBounds()
        UText($viewModel.map({ $0?.title ?? "" }))
          .font(.hkGroteskBold, 18)
          .multiline()
          .alignment(.left)
          .color(0x000000)
          .compressionResistance(y: .required)
        UText($viewModel.map({ $0?.date ?? "" }))
          .font(.hkGroteskSemiBold, 14)
          .lines(1)
          .alignment(.left)
          .color(0x828282)
          .compressionResistance(y: .required)
        tags
          .compressionResistance(y: .required)
      }
      .spacing(8)
      .edgesToSuperview()
    }
  }
}
