import SwiftUI

final class RootHostingController: UIHostingController<RootView> {
  init(repository: NoodsRepository, player: PlayerModel) {
    super.init(rootView: RootView(repository: repository, player: player))
  }

  @MainActor required dynamic init?(coder aDecoder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  /// Noods' tab bar: white, grey icons, black when selected.
  static func styleTabBar() {
    let grey = UIColor(red: 0x82 / 255, green: 0x82 / 255, blue: 0x82 / 255, alpha: 1)
    let font = UIFont(name: "HKGrotesk-SemiBold", size: 10) ?? .systemFont(ofSize: 10, weight: .semibold)

    let appearance = UITabBarAppearance()
    appearance.configureWithOpaqueBackground()
    appearance.backgroundColor = .white
    for item in [appearance.stackedLayoutAppearance, appearance.inlineLayoutAppearance, appearance.compactInlineLayoutAppearance] {
      item.normal.iconColor = grey
      item.normal.titleTextAttributes = [.foregroundColor: grey, .font: font]
      item.selected.iconColor = .black
      item.selected.titleTextAttributes = [.foregroundColor: UIColor.black, .font: font]
    }
    UITabBar.appearance().standardAppearance = appearance
    UITabBar.appearance().scrollEdgeAppearance = appearance
  }
}
