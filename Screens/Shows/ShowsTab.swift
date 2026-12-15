import SwiftUI

/// Hosts the UIKit Shows flow in the SwiftUI tab bar.
struct ShowsTab: UIViewControllerRepresentable {
  let repository: NoodsRepository
  let play: (PlayerItem) -> Void
  /// Space the mini player takes at the bottom, so the lists scroll clear of it.
  let bottomInset: CGFloat

  func makeCoordinator() -> ShowsCoordinator {
    ShowsCoordinator(repository: repository, play: play)
  }

  func makeUIViewController(context: Context) -> UINavigationController {
    context.coordinator.start()
    return context.coordinator.navigationController
  }

  func updateUIViewController(_ uiViewController: UINavigationController, context: Context) {
    uiViewController.additionalSafeAreaInsets.bottom = bottomInset
  }
}
