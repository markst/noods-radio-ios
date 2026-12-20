import Foundation
import SwiftUI

public struct PlayerView: View {
    
    @EnvironmentObject
    var minimizableViewHandler: MinimizableViewHandler
    let settings: ExpandableSettings
    
    public init(settings: ExpandableSettings) {
        self.settings = settings
    }

    // MARK: - View Builder
    
    public var body: some View {
        ZStack(alignment: .top) {
            fullPlayer
            miniPlayer.opacity(1.0 - (minimizableViewHandler.draggedDelta * 5.0))
        }
    }
    
    var fullPlayer: some View {
        FullPlayer(settings: settings)
    }
    
    var miniPlayer: some View {
        ZStack(alignment: .top) {
            Rectangle()
                .fill(.gray)
            HStack {
                ProgressButton()
                VStack(alignment: .leading) {
                    Text("Menage Backburners 2 Snippets")
                    Text("Ménage")
                }
                Spacer()
            }
            .padding()
            .frame(maxWidth: .infinity, maxHeight: settings.minimizedHeight)
        }
    }
}
