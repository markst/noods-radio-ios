import SwiftUI

struct RootView: View {
  let repository: NoodsRepository
  @ObservedObject var player: PlayerModel
  @StateObject private var live: LiveViewModel
  @StateObject private var schedule: ScheduleViewModel

  init(repository: NoodsRepository, player: PlayerModel) {
    self.repository = repository
    self.player = player
    _live = StateObject(wrappedValue: LiveViewModel(repository: repository))
    _schedule = StateObject(wrappedValue: ScheduleViewModel(repository: repository))
  }

  private var playerInset: CGFloat { 0 }

  var body: some View {
    TabView {
      ShowsTab(repository: repository, play: player.play, bottomInset: playerInset)
        .ignoresSafeArea(edges: .top)
        .tabItem { Label("Shows", systemImage: "square.grid.2x2") }

        LiveView(viewModel: live, play: player.play)
          .safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: playerInset) }
          .tabItem { Label("Live", systemImage: "dot.radiowaves.left.and.right") }

        ScheduleView(viewModel: schedule, play: player.play)
          .safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: playerInset) }
          .tabItem { Label("Schedule", systemImage: "calendar") }
    }
    .tint(.black)
    .onReceive(live.$event) { player.refreshLive(.live(event: $0)) }
  }
}
