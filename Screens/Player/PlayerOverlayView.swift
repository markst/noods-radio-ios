import SoundcloudPlayer
import SwiftUI

final class PlayerLayout: ObservableObject {
  /// The tab bar's frame height, including the home-indicator inset. 83 until measured.
  @Published var tabBarHeight: CGFloat = 83
}

/// Reads the height of the tab bar that hosts the view it's attached to.
struct TabBarHeightReader: UIViewControllerRepresentable {
  let onChange: (CGFloat) -> Void

  func makeUIViewController(context: Context) -> Probe {
    Probe(onChange: onChange)
  }

  func updateUIViewController(_ uiViewController: Probe, context: Context) {
    uiViewController.onChange = onChange
  }

  final class Probe: UIViewController {
    var onChange: (CGFloat) -> Void
    private var last: CGFloat = 0

    init(onChange: @escaping (CGFloat) -> Void) {
      self.onChange = onChange
      super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
      fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLayoutSubviews() {
      super.viewDidLayoutSubviews()
      guard let height = tabBarController?.tabBar.frame.height, height > 0, height != last else { return }
      last = height
      DispatchQueue.main.async { [onChange] in onChange(height) }
    }
  }
}

/// The mini player floating above the tab bar, expanding into the full player over the content.
struct PlayerOverlayView: View {
  @ObservedObject var player: PlayerModel
  @ObservedObject var layout: PlayerLayout
  @EnvironmentObject var handler: MinimizableViewHandler

  var body: some View {
    GeometryReader { geo in
      let height = geo.size.height + geo.safeAreaInsets.bottom
      let settings = ExpandableSettings(
        minimizedHeight: 64,
        maximizedHeight: height - layout.tabBarHeight - 16,
        bottomPadding: layout.tabBarHeight + 8,
        expandedBottomPadding: 0,
        cornerRadius: 24
      )

      ZStack(alignment: .bottom) {
        Color.black.opacity(handler.draggedDelta * 0.5)
          .ignoresSafeArea()
          .allowsHitTesting(handler.draggedDelta > 0.9)
          .onTapGesture { withAnimation(.spring(response: 0.3)) { handler.toggle() } }

        if player.item != nil {
          PlayerView(player: player, settings: settings)
            .expandable(with: handler, settings: settings)
        }
      }
      .frame(width: geo.size.width, height: height, alignment: .bottom)
      .ignoresSafeArea(edges: .bottom)
    }
  }
}
