import SoundcloudPlayer
import StreamPlayer
import SwiftUI

/// The collapsed (mini) and expanded (full) player, cross-faded by the expandable handler's `draggedDelta`.
struct PlayerView: View {
  @ObservedObject var player: PlayerModel
  @EnvironmentObject var handler: MinimizableViewHandler
  let settings: ExpandableSettings

  var body: some View {
    if let item = player.item {
      // The expandable modifier resizes this view. The full player is taller than the collapsed frame,
      // so it's an overlay: it overflows downwards, and doesn't push the mini player out of the frame.
      Color.clear
        // Black when collapsed, white when expanded, so the cross-fade never passes through grey boxes.
        .background(Color(white: min(1, handler.draggedDelta * 4)))
        .overlay(alignment: .top) {
        ZStack(alignment: .top) {
          FullPlayer(player: player, item: item, settings: settings)
            .opacity(min(1, max(0, (handler.draggedDelta - 0.15) / 0.35)))
            .allowsHitTesting(handler.draggedDelta >= 0.5)
          MiniPlayer(player: player, item: item, settings: settings)
            .opacity(max(0, 1 - handler.draggedDelta * 4))
            .allowsHitTesting(handler.draggedDelta < 0.5)
        }
      }
    }
  }
}

// MARK: - Shared pieces

/// Play, pause or a spinner, depending on what the player is doing.
private struct PlaybackGlyph: View {
  @ObservedObject var player: PlayerModel
  let diameter: CGFloat
  let color: Color

  var body: some View {
    if player.isResolving || player.state == .buffering {
      ProgressView().tint(color)
    } else if player.state == .playing {
      Image(systemName: "pause.fill")
        .font(.system(size: diameter * 0.34))
        .foregroundColor(color)
    } else {
      PlayGlyph(diameter: diameter, color: color)
    }
  }
}

private struct Artwork: View {
  let url: URL?

  var body: some View {
    RemoteImage(url: url)
  }
}

// MARK: - Mini

private struct MiniPlayer: View {
  @ObservedObject var player: PlayerModel
  let item: PlayerItem
  let settings: ExpandableSettings

  var body: some View {
    ZStack(alignment: .bottom) {
      HStack(spacing: 12) {
        Artwork(url: item.artworkURL)
          .frame(width: 44, height: 44)
          .clipShape(RoundedRectangle(cornerRadius: 2))

        VStack(alignment: .leading, spacing: 2) {
          Text(item.title)
            .font(.hkBold(15))
            .foregroundColor(.white)
            .lineLimit(1)
          if item.isLive {
            LiveTag(color: .white)
          } else if let subtitle = item.subtitle {
            Text(subtitle)
              .font(.hkSemiBold(12))
              .foregroundColor(.noodsGrey)
              .lineLimit(1)
          }
        }

        Spacer(minLength: 0)

        Button(action: player.togglePlaying) {
          ZStack {
            Circle().strokeBorder(Color.white, lineWidth: 1.5)
            PlaybackGlyph(player: player, diameter: 40, color: .white)
          }
          .frame(width: 40, height: 40)
        }
        .accessibilityIdentifier("miniPlayerToggle")
      }
      .padding(.horizontal, 12)
      .frame(maxHeight: .infinity)

      if !item.isLive {
        GeometryReader { geo in
          ZStack(alignment: .leading) {
            Color.noodsTrack
            Color.white.frame(width: geo.size.width * fraction)
          }
        }
        .frame(height: 2)
      }
    }
    .frame(height: settings.minimizedHeight)
    .accessibilityElement(children: .contain)
    .accessibilityIdentifier("miniPlayer")
  }

  private var fraction: CGFloat {
    guard let progress = player.progress, progress.duration.isFinite, progress.duration > 0 else { return 0 }
    return CGFloat(min(1, max(0, progress.progress / progress.duration)))
  }
}

// MARK: - Full

private struct FullPlayer: View {
  @ObservedObject var player: PlayerModel
  @EnvironmentObject var handler: MinimizableViewHandler
  let item: PlayerItem
  let settings: ExpandableSettings

  @State private var scrubPosition: Double = 0
  @State private var isScrubbing = false

  var body: some View {
    VStack(spacing: 20) {
      topRow

      Artwork(url: item.artworkURL)
        .aspectRatio(1, contentMode: .fit)
        .frame(maxWidth: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 4))

      VStack(alignment: .leading, spacing: 8) {
        Text(item.title)
          .font(.hkBold(22))
          .foregroundColor(.black)
          .lineLimit(3)
        if item.isLive {
          HStack(spacing: 8) {
            LiveTag(color: .black)
            if let subtitle = item.subtitle {
              Text(subtitle).font(.hkSemiBold(14)).foregroundColor(.noodsGrey)
            }
          }
        } else if let subtitle = item.subtitle {
          Text(subtitle)
            .font(.hkSemiBold(14))
            .foregroundColor(.noodsGrey)
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)

      if !item.isLive {
        slider
      }

      Spacer(minLength: 0)

      controls

      Spacer(minLength: 0)

      if let message = player.errorMessage {
        Text(message)
          .font(.hkRegular(12))
          .foregroundColor(.red)
      }
    }
    .padding(.horizontal, 20)
    .padding(.top, 8)
    .padding(.bottom, 28)
    .frame(maxWidth: .infinity)
    .frame(height: settings.maximizedHeight, alignment: .top)
  }

  private var topRow: some View {
    ZStack {
      Text("NOW PLAYING")
        .font(.neueMachinaLight(14))
        .kerning(0.7)
        .foregroundColor(.black)
      HStack {
        Button(action: { withAnimation(.spring(response: 0.3)) { handler.toggle() } }) {
          Image(systemName: "chevron.down")
            .font(.system(size: 18, weight: .semibold))
            .foregroundColor(.black)
            .frame(width: 44, height: 44, alignment: .leading)
        }
        .accessibilityIdentifier("collapsePlayer")
        Spacer()
      }
    }
    .frame(height: 44)
  }

  private var duration: Double {
    guard let duration = player.progress?.duration, duration.isFinite else { return 0 }
    return duration
  }

  private var slider: some View {
    VStack(spacing: 4) {
      Slider(
        value: $scrubPosition,
        in: 0...max(duration, 1),
        onEditingChanged: { editing in
          isScrubbing = editing
          if !editing { player.seek(to: scrubPosition) }
        }
      )
      .tint(.black)
      .onReceive(player.$progress) { progress in
        guard !isScrubbing, let progress else { return }
        scrubPosition = progress.progress
      }

      HStack {
        Text(Self.format(scrubPosition, long: duration >= 3600))
        Spacer()
        Text("-" + Self.format(max(0, duration - scrubPosition), long: duration >= 3600))
      }
      .font(.hkMedium(12))
      .foregroundColor(.noodsGrey)
    }
  }

  private var controls: some View {
    HStack(spacing: 40) {
      if !item.isLive {
        Button(action: { player.skip(-30) }) {
          Image(systemName: "gobackward.30").font(.system(size: 28)).foregroundColor(.black)
        }
      }

      Button(action: player.togglePlaying) {
        ZStack {
          Circle().fill(Color.black)
          PlaybackGlyph(player: player, diameter: 72, color: .white)
        }
        .frame(width: 72, height: 72)
      }
      .accessibilityIdentifier("fullPlayerToggle")

      if !item.isLive {
        Button(action: { player.skip(30) }) {
          Image(systemName: "goforward.30").font(.system(size: 28)).foregroundColor(.black)
        }
      }
    }
  }

  private static func format(_ seconds: Double, long: Bool) -> String {
    let formatter = DateComponentsFormatter()
    formatter.allowedUnits = long ? [.hour, .minute, .second] : [.minute, .second]
    formatter.unitsStyle = .positional
    formatter.zeroFormattingBehavior = .pad
    return formatter.string(from: max(0, seconds)) ?? "0:00"
  }
}
