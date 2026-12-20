import SwiftUI
import SwiftData

@available(iOS 17.0, *)
struct ContentView: View {
    @ObservedObject var miniHandler: MinimizableViewHandler = MinimizableViewHandler()
    
    private let expandableSettings = ExpandableSettings(
        minimizedHeight: 70,
        maximizedHeight: 600,
        bottomPadding: 52, // Use a `TabBarAccessor`?
        expandedBottomPadding: 8,
        cornerRadius: 35
    )
    
    var body: some View {
        ZStack(alignment: .bottom) {
            TabView {
                Group {
                    ItemListView()
                        .tabItem {
                            Label("Menu", systemImage: "list.dash")
                        }
                    ItemListView()
                        .tabItem {
                            Label("Order", systemImage: "square.and.pencil")
                        }
                }
                .toolbarBackground(.orange, for: .tabBar)
                .toolbarBackground(.visible, for: .tabBar)
            }
            Rectangle()
                .fill(Color.gray.opacity(miniHandler.draggedDelta))
                .allowsHitTesting(miniHandler.draggedDelta > 0.9)
                .ignoresSafeArea()
                .onTapGesture(perform: {
                    withAnimation(.spring(response: 0.3)) {
                        miniHandler.toggle()
                    }
                })
            
            PlayerView(settings: expandableSettings)
                .expandable(with: miniHandler, settings: expandableSettings)
            
        }
        .environmentObject(self.miniHandler)
    }
}

@available(iOS 17.0, *)
#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}
