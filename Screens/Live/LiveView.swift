import SwiftUI

struct LiveView: View {
  @ObservedObject var viewModel: LiveViewModel
  let play: (PlayerItem) -> Void

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 20) {
        RemoteImage(url: viewModel.event?.imageURL)
        .aspectRatio(1, contentMode: .fit)
        .frame(maxWidth: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 4))

        HStack(spacing: 10) {
          Button(action: { play(.live(event: viewModel.event)) }) {
            ZStack {
              Circle().fill(Color.black)
              if viewModel.isLoading {
                ProgressView().tint(.white)
              } else {
                PlayGlyph(diameter: 60, color: .white)
              }
            }
            .frame(width: 60, height: 60)
          }
          .accessibilityIdentifier("livePlayButton")

          VStack(alignment: .leading, spacing: 6) {
            Text(viewModel.event?.title ?? "Noods Radio")
              .font(.hkBold(18))
              .foregroundColor(.black)
            if let event = viewModel.event {
              Text(event.timeRange)
                .font(.hkBold(14))
                .foregroundColor(.noodsGrey)
            }
          }
          Spacer(minLength: 0)
        }

        if let description = viewModel.event?.description, !description.isEmpty {
          Text(description)
            .font(.hkRegular(16))
            .foregroundColor(.black)
        }
      }
      .padding(20)
    }
    .background(Color.white)
    .refreshable { await viewModel.refresh() }
    .task { await viewModel.refresh() }
  }
}
