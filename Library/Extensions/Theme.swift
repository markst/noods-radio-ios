import SwiftUI

// Noods' palette and type, for the SwiftUI screens.

extension Color {
  /// Tags, muted text and borders.
  static let noodsGrey = Color(red: 0x82 / 255, green: 0x82 / 255, blue: 0x82 / 255)
  /// Slider and progress tracks on black.
  static let noodsTrack = Color(red: 0x44 / 255, green: 0x44 / 255, blue: 0x44 / 255)
}

extension Font {
  static func hkBold(_ size: CGFloat) -> Font { .custom("HKGrotesk-Bold", size: size) }
  static func hkSemiBold(_ size: CGFloat) -> Font { .custom("HKGrotesk-SemiBold", size: size) }
  static func hkMedium(_ size: CGFloat) -> Font { .custom("HKGrotesk-Medium", size: size) }
  static func hkRegular(_ size: CGFloat) -> Font { .custom("HKGrotesk-Regular", size: size) }
  static func neueMachinaLight(_ size: CGFloat) -> Font { .custom("NeueMachina-Light", size: size) }
}

/// The bordered uppercase tag used for genres on the site, here marking a live stream.
struct LiveTag: View {
  let color: Color

  var body: some View {
    Text("LIVE")
      .font(.hkSemiBold(10))
      .foregroundColor(color)
      .padding(4)
      .overlay(RoundedRectangle(cornerRadius: 2).stroke(Color.noodsGrey, lineWidth: 0.5))
  }
}

/// The play triangle, sized relative to the circle it sits in so it never crowds the ring.
struct PlayGlyph: View {
  let diameter: CGFloat
  let color: Color

  var body: some View {
    Image("noods-play")
      .renderingMode(.template)
      .resizable()
      .scaledToFit()
      .frame(height: diameter * 0.34)
      .foregroundColor(color)
      .offset(x: diameter * 0.03)
  }
}

/// Stand-in for missing artwork: the Noods wordmark on black.
struct ArtworkPlaceholder: View {
  var body: some View {
    ZStack {
      Color.black
      Image("noods-logo")
        .resizable()
        .scaledToFit()
        .padding(4)
    }
  }
}

/// Remote artwork that survives lazy containers. `AsyncImage` cancels its request when a lazy row
/// scrolls away and then stays failed; `task(id:)` simply loads again when the view reappears.
struct RemoteImage: View {
  let url: URL?
  @State private var image: UIImage?

  var body: some View {
    // The picture is an overlay, so a wide or tall image can't stretch whatever it's placed in:
    // `scaledToFill` reports the image's own proportions, and Noods artwork isn't always square.
    Color.clear
      .overlay {
        if let image {
          Image(uiImage: image).resizable().scaledToFill()
        } else {
          ArtworkPlaceholder()
        }
      }
      .clipped()
      .task(id: url) { await load() }
  }

  private func load() async {
    guard let url else {
      image = nil
      return
    }
    if let cached = ImageCache.shared.object(forKey: url as NSURL) {
      image = cached
      return
    }
    // The view is reused for other URLs: never keep showing the previous one while this loads.
    image = nil
    guard let (data, _) = try? await URLSession.shared.data(from: url),
          !Task.isCancelled,
          let loaded = UIImage(data: data) else { return }
    ImageCache.shared.setObject(loaded, forKey: url as NSURL)
    image = loaded
  }
}
