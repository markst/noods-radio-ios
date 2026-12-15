import SoundcloudPlayer
import SwiftUI

struct RootView: View {
  let repository: NoodsRepository
  @ObservedObject var player: PlayerModel
  @StateObject private var live: LiveViewModel
  @StateObject private var schedule: ScheduleViewModel
  @StateObject private var handler = MinimizableViewHandler()
  @StateObject private var layout = PlayerLayout()
  @State private var keyboardVisible = false

  init(repository: NoodsRepository, player: PlayerModel) {
    self.repository = repository
    self.player = player
    _live = StateObject(wrappedValue: LiveViewModel(repository: repository))
    _schedule = StateObject(wrappedValue: ScheduleViewModel(repository: repository))
  }

  /// Space the mini player takes above the tab bar (its 64pt plus an 8pt gap).
  private var playerInset: CGFloat { player.item == nil || keyboardVisible ? 0 : 72 }

  var body: some View {
    ZStack(alignment: .bottom) {
      TabView {
        ShowsTab(repository: repository, play: player.play, bottomInset: playerInset)
          .ignoresSafeArea(edges: .top)
          .background(TabBarHeightReader { layout.tabBarHeight = $0 })
          .tabItem { Label("Shows", systemImage: "square.grid.2x2") }

        LiveView(viewModel: live, play: player.play)
          .safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: playerInset) }
          .tabItem { Label("Live", systemImage: "dot.radiowaves.left.and.right") }

        ScheduleView(viewModel: schedule, play: player.play)
          .safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: playerInset) }
          .tabItem { Label("Schedule", systemImage: "calendar") }

        ChatView(extraBottomInset: keyboardVisible ? 56 : 0)
          // The web view ignores safe-area insets, so make room for the mini player with padding.
          .padding(.bottom, playerInset == 0 ? 0 : playerInset + 8)
          // The web view handles the keyboard itself, scrolling the focused field into view.
          .ignoresSafeArea(.keyboard)
          .tabItem { Label("Chat", systemImage: "bubble.left.and.bubble.right") }
      }
      .tint(.black)

      PlayerOverlayView(player: player, layout: layout)
        // The mini player would sit on top of the keyboard and whatever is being typed into.
        .opacity(keyboardVisible ? 0 : 1)
        .allowsHitTesting(!keyboardVisible)
    }
    .environmentObject(handler)
    .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in keyboardVisible = true }
    .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in keyboardVisible = false }
    .onReceive(live.$event) { player.refreshLive(.live(event: $0)) }
  }
}
