import SwiftUI

struct ShowsHomeView: View {
  @ObservedObject var viewModel: ShowsHomeViewModel

  var body: some View {
    GeometryReader { geo in
      let cardWidth = (geo.size.width * 0.78).rounded()
      ScrollView {
        LazyVStack(alignment: .leading, spacing: 32) {
          Text("SHOWS")
            .font(.neueMachinaLight(32))
            .foregroundColor(.black)
            .padding(.horizontal, 20)

          showRow("Latest", viewModel.latest, width: cardWidth)
          showRow("Featured", viewModel.featured, width: cardWidth)
          collectionRow("Series", viewModel.series)
          collectionRow("Takeovers", viewModel.takeovers)
          residentRow("Residents", viewModel.residents)

          if viewModel.isLoading && viewModel.isEmpty {
            ProgressView().frame(maxWidth: .infinity).padding(40)
          }
          if let message = viewModel.errorMessage, viewModel.isEmpty {
            Text(message).font(.hkRegular(14)).foregroundColor(.noodsGrey).padding(20)
          }
        }
        .padding(.top, 8)
        .padding(.bottom, 24)
      }
      .refreshable { await viewModel.refresh() }
      .overlay(alignment: .top) {
        // Keep scrolled content from showing through the status bar.
        Color.white.frame(height: geo.safeAreaInsets.top).ignoresSafeArea(edges: .top)
      }
    }
    .background(Color.white)
    .task { await viewModel.refresh() }
  }

  // MARK: - Rows

  @ViewBuilder
  private func showRow(_ title: String, _ shows: [ShowViewModel], width: CGFloat) -> some View {
    if !shows.isEmpty {
      Row(title: title) {
        ForEach(shows, id: \.identity) { show in
          ShowCard(show: show, width: width)
            .allowsHitTesting(false)
            .contentShape(Rectangle())
            .onTapGesture { viewModel.onSelect(show) }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(show.title)
            .accessibilityAddTraits(.isButton)
            .accessibilityIdentifier("showCard")
        }
      }
    }
  }

  @ViewBuilder
  private func collectionRow(_ title: String, _ collections: [ShowCollection]) -> some View {
    if !collections.isEmpty {
      Row(title: title) {
        ForEach(collections) { collection in
          SquareCard(
            image: collection.artwork,
            title: collection.title,
            subtitle: collection.shows.count == 1 ? "1 show" : "\(collection.shows.count) shows",
            side: 160
          )
        }
      }
    }
  }

  @ViewBuilder
  private func residentRow(_ title: String, _ residents: [ResidentSummary]) -> some View {
    if !residents.isEmpty {
      Row(title: title) {
        ForEach(residents) { resident in
          SquareCard(image: resident.image, title: resident.title, subtitle: nil, side: 130)
        }
      }
    }
  }
}

// MARK: - Pieces

private struct Row<Content: View>: View {
  let title: String
  @ViewBuilder let content: Content

  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      Text(title.uppercased())
        .font(.hkBold(16))
        .kerning(0.5)
        .foregroundColor(.black)
        .padding(.horizontal, 20)
      ScrollView(.horizontal, showsIndicators: false) {
        LazyHStack(alignment: .top, spacing: 14) {
          content
        }
        .padding(.horizontal, 20)
      }
    }
  }
}

private struct SquareCard: View {
  let image: URL?
  let title: String
  let subtitle: String?
  let side: CGFloat

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      RemoteImage(url: image)
      .frame(width: side, height: side)
      .clipShape(RoundedRectangle(cornerRadius: 4))

      Text(title)
        .font(.hkBold(15))
        .foregroundColor(.black)
        .lineLimit(2)
        .multilineTextAlignment(.leading)
      if let subtitle {
        Text(subtitle)
          .font(.hkSemiBold(13))
          .foregroundColor(.noodsGrey)
      }
    }
    .frame(width: side, alignment: .leading)
  }
}

/// Hosts the Shows tab's SwiftUI home in the UIKit navigation stack, which hides its bar on this screen.
final class ShowsHomeViewController: UIHostingController<ShowsHomeView> {
  init(viewModel: ShowsHomeViewModel) {
    super.init(rootView: ShowsHomeView(viewModel: viewModel))
  }

  @MainActor required dynamic init?(coder aDecoder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    navigationController?.setNavigationBarHidden(true, animated: animated)
  }
}
