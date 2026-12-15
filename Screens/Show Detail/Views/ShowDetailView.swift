import UIKitPlus

class ShowDetailView: UView {
  
  var refreshControl: URefreshControl = URefreshControl()
  let playButton: LoadingButton = {
    let button = LoadingButton()
    // The resized play image no longer carries the asset name as its label.
    button.accessibilityLabel = "Play"
    button.accessibilityIdentifier = "showPlayButton"
    return button
  }()
  private let tags = TagFlowView()
  private let artwork = RemoteUImage(nil)
  var viewModel: ShowDetailProtocol?

  @UState var show: ShowDetailViewOutput?
  
  override func buildView() {
    super.buildView()

    $show.listen { [weak self] (new: ShowDetailViewOutput?) in
      self?.tags.genres = new?.genres ?? []
      self?.artwork.setURL(new?.image)
    }

    body {
      UScrollView() {
        UVStack {
          // Header:
          UView() {
            artwork
              .background(.gray)
              .mode(.scaleAspectFill)
              .edgesToSuperview()
            // Show details:
            UView() {
              UHStack() {
                UView() {
                  playButton
                    .image(.play(height: 20))
                    .centerInSuperview(x: 4, y: 0)
                }
                .aspectRatio()
                .circle()
                .background(.black)
                .size(60)
                UVStack {
                  // Show title:
                  UText($show.map({ $0?.title ?? "" }))
                    .font(.hkGroteskBold, 18)
                    .multiline()
                    .alignment(.left)
                    .color(0x000000)
                    .compressionResistance(y: .required)
                  UText($show.map({ $0?.date ?? "" }))
                    .font(.hkGroteskBold, 14)
                    .lines(1)
                    .alignment(.left)
                    .color(0x828282)
                    .compressionResistance(y: .required)
                  tags
                    .compressionResistance(y: .required)
                }
                .spacing(6)
              }
              .spacing(10)
              .edgesToSuperview(10)
              .alignment(.center)
              .distribution(.fill)
            }
            .background(.white)
            .corners(4, [.topLeft, .topRight])
            .shadow(.black, opacity: 0.2, x: 0, y: 0, radius: 6)
            .height(>=96)
            .edgesToSuperview(leading: 20, trailing: -20, bottom: 0)
          }
          .compressionResistance(y: .required)
          .masksToBounds()
          .aspectRatio()

          // Description
          UView() {
            UText($show.map { $0?.descriptio ?? "No Description" })
              .color(.black)
              .font(.hkGroteskRegular, 16)
              .multiline()
              .alignment(.left)
              .compressionResistance(y: .required)
              .edgesToSuperview(top: 20, leading: 20, trailing: -20, bottom: -30)
            UView()
              .height(1)
              .background(.black)
              .edgesToSuperview(leading: 20, trailing: -20, bottom: 0)
          }
          .hidden($show.map { $0?.descriptio?.string.isEmpty == true })
          // Tracklist:
          UView() {
            UVStack() {
              UText("Artist — Track Name")
                .font(.neueMachinaLight, 18)
                .compressionResistance(y: .required)
              UText($show.map { $0?.tracklist ?? .init(string: "No Tracklist :(") })
                .color(0x666666)
                .font(.hkGroteskRegular, 14)
                .multiline()
                .alignment(.left)
                .compressionResistance(y: .required)
              UView()
                .height(1)
                .background(.black)
            }
            .spacing(20)
            .edgesToSuperview(20)
          }
          .hidden($show.map { $0?.tracklist?.string.isEmpty == true })
        }
        .spacing(10)
        .widthToSuperview(multipliedBy: 1.0, priority: .defaultHigh)
        .edgesToSuperview()
      }
      .background(.white)
      .refreshControl(refreshControl.onRefresh { [unowned self] in
        viewModel?.refresh.accept(())
      })
      .edgesToSuperview()
    }
  }
  
  // MARK: Functions

  func display(_ error: Error) {
    body {
      UText(error.localizedDescription)
        .centerInSuperview()
    }
  }
}

#if canImport(SwiftUI)

import SwiftUI

extension ShowDetailView: Then { }

@available(iOS 13.0, *)
struct ShowDetailView_Preview: PreviewProvider, DeclarativePreview {
  static var preview: UIKitPlus.Preview {
    Preview {
      ShowDetailView(frame: .init(x: 0, y: 0, width: 320, height: 320))
        .do({ $0.show = ShowViewModel(show: ShowDetail.mock) })
        .background(.red)
        .edgesToSuperview()
    }
    .colorScheme(.light)
    .device(.iPhoneX)
    .language(.en)
  }
}

#endif
