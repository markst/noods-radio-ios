import SwiftUI

struct ProgressButton: View {
    @State private var progress: Double = 0.4

    var body: some View {
        Button(action: {
            withAnimation {
                progress = min(progress + 0.1, 1.0)
            }
        }) {
            ZStack {
                Circle()
                    .fill(.white)

                Circle()
                    .stroke(lineWidth: 6)
                    .foregroundColor(.black)
                
                Circle()
                    .trim(from: 0.0, to: CGFloat(progress))
                    .stroke(style: StrokeStyle(lineWidth: 6, lineCap: .butt, lineJoin: .miter))
                    .foregroundColor(.orange)
                    .rotationEffect(Angle(degrees: -90))
                    .animation(.linear(duration: 0.2), value: progress)

                Image(systemName: "pause.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.black)
            }
        }
        .frame(width: 45, height: 45)
    }
}

#Preview {
    ProgressButton()
}
