import SwiftUI

struct DownChevronButton: View {
    var body: some View {
        Button(action: {
            // Action for the button tap
        }) {
            Image(systemName: "chevron.down")
                .offset(.init(width: 0, height: 2))
                .font(.system(size: 24))
                .foregroundColor(.white)
                .frame(width: 45, height: 45)
                .background(Circle().fill(Color.black))
        }
    }
}

#Preview {
    DownChevronButton()
}
