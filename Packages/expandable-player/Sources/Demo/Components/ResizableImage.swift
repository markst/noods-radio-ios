import Foundation
import SwiftUI

struct ResizableImage: View {
    let image: UIImage
    let contentMode: ContentMode
    
    var body: some View {
        GeometryReader { geometry in
            let parentAspectRatio = geometry.size.width / geometry.size.height
            let imageAspectRatio = image.size.width / image.size.height
            
            if parentAspectRatio > imageAspectRatio {
                // Parent is wider than the image aspect ratio
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
                    .frame(width: geometry.size.height * imageAspectRatio, height: geometry.size.height)
            } else {
                // Parent is taller than the image aspect ratio
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
                    .frame(width: geometry.size.width, height: geometry.size.width / imageAspectRatio)
            }
        }
    }
}
