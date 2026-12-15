import SwiftUI

struct RootView: View {
  let repository: NoodsRepository
  @ObservedObject var player: PlayerModel

  var body: some View {
    TabView {
      ShowsTab(repository: repository, play: player.play, bottomInset: 0)
        .ignoresSafeArea(edges: .top)
        .tabItem { Label("Shows", systemImage: "square.grid.2x2") }
    }
    .tint(.black)
  }
}
