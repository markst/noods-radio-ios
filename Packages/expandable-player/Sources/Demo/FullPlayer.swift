import SwiftUI

struct FullPlayer: View {
    
    let settings: ExpandableSettings
    
    init(settings: ExpandableSettings) {
        self.settings = settings
    }
    
    var body: some View {
        ZStack(alignment: .top) {
            GeometryReader { geo in
                Image(.init(name: "tree-frog", bundle: .module))
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: settings.maximizedHeight)
            }
            .allowsHitTesting(false)
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Menage Backburners 2 Snippets")
                        .foregroundColor(.white)
                        .background(Color.black)

                    Text("Ménage")
                        .foregroundColor(.white)
                        .background(Color.black)

                    Text("Behind this track")
                        .foregroundColor(.white)
                        .background(Color.black)
                        .padding(.top, 10)
                }
                
                Spacer()
                
                DownChevronButton()
            }
            .padding(.top, 20)
            .padding(.horizontal, 20)
            .frame(height: 70)
        }
        .frame(maxWidth: .infinity, alignment: .top)
        .clipped()
    }
}

#Preview {
    FullPlayer(settings: .init(
        minimizedHeight: 100,
        maximizedHeight: 600,
        bottomPadding: 0,
        expandedBottomPadding: 0,
        cornerRadius: 0)
    )
}
