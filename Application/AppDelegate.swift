import UIKitPlus

// UIKitPlus's `BaseApp` is the `@UIApplicationMain` entry point, so the SwiftUI root is hosted from it.
class AppDelegate: BaseApp {

  @AppBuilder override var body: AppBuilderContent {
    Lifecycle
      .didFinishLaunching { [unowned self] in
        // Avoid loading the root view if rendering previews:
        if ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1" {
          return
        }
        // Disable animation when UI testing:
        if ProcessInfo.processInfo.arguments.contains("NoAnimations") {
          UIView.setAnimationsEnabled(false)
        }
        RootHostingController.styleTabBar()

        // `PlayerModel` configures the remote command center, which needs `UIApplication.shared`,
        // so it can't be a stored property of this `UIApplication` subclass.
        let repository: NoodsRepository = SharedScheduleRepository(Repository())
        let player = PlayerModel()
        mainScene
          .mainScreen({ RootHostingController(repository: repository, player: player) })
          .switch(to: .main, animation: .fade)
      }
      .supportedInterfaceOrientations { window in
          .portrait
      }

    MainScene { .splash }
    .splashScreen {
      // Return animated splash:
      UIViewController()
    }
  }
}
