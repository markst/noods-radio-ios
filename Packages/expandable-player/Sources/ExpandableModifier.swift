import Foundation
import SwiftUI

struct ExpandableModifier: ViewModifier {
    @ObservedObject var miniHandler: MinimizableViewHandler
    let settings: ExpandableSettings
    
    func body(content: Content) -> some View {
        content
            .cornerRadius(settings.cornerRadius - (20 * miniHandler.draggedDelta))
            .frame(height: settings.minimizedHeight + (miniHandler.draggedDelta * settings.heightDiff))
            .padding(.bottom, settings.bottomPadding + (settings.expandedBottomPadding * miniHandler.draggedDelta))
            .padding(.horizontal, (1.0 - miniHandler.draggedDelta) * 6)
            .clipped()
            .onTapGesture(perform: {
                withAnimation(.spring(response: 0.3)) {
                    miniHandler.toggle()
                }
            })
            .gesture(
                DragGesture(minimumDistance: 4, coordinateSpace: .global)
                    .onChanged { drag in
                        miniHandler.draggedDelta = calculateDragPercentage(drag.translation.height)
                    }
                    .onEnded { drag in
                        let percentage = calculateDragPercentage(drag.predictedEndTranslation.height)
                        withAnimation(.spring()) {
                            miniHandler.draggedDelta = percentage >= 0.5 ? 1.0 : 0
                            miniHandler.expanded = percentage >= 0.5
                        }
                    }
            )
    }
    
    // Calculate drag percentage based on translation height
    private func calculateDragPercentage(_ translationHeight: CGFloat) -> CGFloat {
        let maxDragHeight = settings.maximizedHeight - settings.minimizedHeight
        let delta = max(0, (miniHandler.expanded ? translationHeight : -translationHeight) / maxDragHeight)
        return (miniHandler.expanded ? 1.0 - delta : delta).clamped(to: 0...1.0)
    }
}


public extension View {
    func expandable(with handler: MinimizableViewHandler, settings: ExpandableSettings) -> some View {
        self.modifier(ExpandableModifier(miniHandler: handler, settings: settings))
    }
}

extension Comparable {
    func clamped(to limits: ClosedRange<Self>) -> Self {
        return min(max(self, limits.lowerBound), limits.upperBound)
    }
}
