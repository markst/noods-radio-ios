import Foundation

public class MinimizableViewHandler: ObservableObject {
    @Published public var draggedDelta: CGFloat = 0
    @Published public var expanded: Bool = true
    
    public init(expanded: Bool = false) {
        self.draggedDelta = expanded ? 1.0 : 0
        self.expanded = expanded
    }
    
    public func toggle() {
        expanded = !expanded
        draggedDelta = expanded ? 1.0 : 0
    }
}

