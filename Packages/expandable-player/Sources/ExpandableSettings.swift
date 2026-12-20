import Foundation

public struct ExpandableSettings {
    public let minimizedHeight: CGFloat
    public let maximizedHeight: CGFloat
    let bottomPadding: CGFloat
    let expandedBottomPadding: CGFloat
    let cornerRadius: CGFloat
    
    var heightDiff: CGFloat {
        maximizedHeight - minimizedHeight
    }
    
    public init(
        minimizedHeight: CGFloat,
        maximizedHeight: CGFloat,
        bottomPadding: CGFloat,
        expandedBottomPadding: CGFloat,
        cornerRadius: CGFloat
    ) {
        self.minimizedHeight = minimizedHeight
        self.maximizedHeight = maximizedHeight
        self.bottomPadding = bottomPadding
        self.expandedBottomPadding = expandedBottomPadding
        self.cornerRadius = cornerRadius
    }
}
