import SwiftUI

struct ScheduleView: View {
  @ObservedObject var viewModel: ScheduleViewModel
  let play: (PlayerItem) -> Void

  private static let weekday: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateFormat = "EEEE"
    return formatter
  }()

  private static let time: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateFormat = "HH:mm"
    return formatter
  }()

  var body: some View {
    Group {
      ScrollView {
        LazyVStack(spacing: 0) {
          ForEach(viewModel.selectedEvents, id: \.start) { event in
            row(event)
          }
          if viewModel.isLoading, viewModel.days.isEmpty {
            ProgressView().padding(40)
          }
          if let message = viewModel.errorMessage, viewModel.days.isEmpty {
            Text(message).font(.hkRegular(14)).foregroundColor(.noodsGrey).padding(20)
          }
        }
        .padding(.horizontal, 12)
      }
      .refreshable { await viewModel.refresh() }
      .safeAreaInset(edge: .top, spacing: 0) {
        pills
      }
    }
    .background(Color.white)
    .task { await viewModel.refresh() }
  }

  private var pills: some View {
      ScrollView(.horizontal, showsIndicators: false) {
        HStack(spacing: 10) {
          ForEach(viewModel.days) { day in
            let selected = day.start == viewModel.selectedDay
            Button(Self.weekday.string(from: day.start).uppercased()) {
              viewModel.selectedDay = day.start
            }
            .font(.hkBold(16))
            .foregroundColor(selected ? .white : .black)
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
            .background(Capsule().fill(selected ? Color.black : Color.white))
            .overlay(Capsule().stroke(Color.black, lineWidth: 2))
          }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
      }
    .background(Color.white)
  }

  @ViewBuilder
  private func row(_ event: ScheduleEvent) -> some View {
    let onAir = viewModel.isOnAir(event)
    HStack(alignment: .bottom) {
      VStack(alignment: .leading, spacing: 6) {
        Text("\(Self.time.string(from: event.start)) → \(Self.time.string(from: event.end))")
          .font(.hkBold(16))
          .foregroundColor(onAir ? Color.white.opacity(0.6) : .noodsGrey)
        Text(event.title)
          .font(.hkBold(26))
          .foregroundColor(onAir ? .white : .black)
          .multilineTextAlignment(.leading)
      }
      Spacer(minLength: 8)
      if onAir {
        HStack(spacing: 6) {
          Circle().fill(Color.red).frame(width: 7, height: 7)
          Text("ON AIR").font(.hkBold(16)).foregroundColor(.white)
        }
        .padding(.bottom, 6)
      }
    }
    .padding(.horizontal, 20)
    .padding(.vertical, 20)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(RoundedRectangle(cornerRadius: 24).fill(onAir ? Color.black : Color.clear))
    .contentShape(Rectangle())
    .onTapGesture { if onAir { play(.live(event: event)) } }
  }
}
