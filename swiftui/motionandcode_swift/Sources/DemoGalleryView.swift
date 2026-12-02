import SwiftUI

struct DemoGalleryView: View {
  private let columns = [
    GridItem(.flexible(), spacing: 12),
    GridItem(.flexible(), spacing: 12),
  ]

  var body: some View {
    NavigationStack {
      ScrollView {
        VStack(alignment: .leading, spacing: 0) {
          GalleryHeader()

          LazyVGrid(columns: columns, spacing: 14) {
            ForEach(DemoCatalog.all) { demo in
              NavigationLink(value: demo.id) {
                DemoPoster(demo: demo)
              }
              .buttonStyle(.plain)
              .accessibilityLabel("Play \(demo.title)")
            }
          }
          .padding(.horizontal, 18)
          .padding(.bottom, 40)
        }
      }
      .scrollIndicators(.hidden)
      .background(Color(red: 0.027, green: 0.027, blue: 0.032))
      .toolbar(.hidden, for: .navigationBar)
      .navigationDestination(for: DemoID.self) { id in
        DemoPlayerView(id: id)
      }
    }
  }
}

private struct GalleryHeader: View {
  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      HStack {
        Text("MOTION / CODE")
          .font(.system(size: 11, weight: .heavy))
          .tracking(2.8)

        Spacer()

        Text("\(DemoCatalog.all.count) STUDIES")
          .font(.system(size: 8, weight: .bold))
          .tracking(1.3)
          .foregroundStyle(.secondary)
          .padding(.horizontal, 10)
          .padding(.vertical, 7)
          .overlay(Capsule().stroke(Color.white.opacity(0.18)))
      }

      Text("SWIFTUI\nANIMATIONS")
        .font(.system(size: 43, weight: .black, design: .default))
        .tracking(-2.1)
        .lineSpacing(-8)
        .padding(.top, 31)

      Text("SELECT A STUDY TO PLAY")
        .font(.system(size: 9, weight: .regular))
        .tracking(2)
        .foregroundStyle(Color.white.opacity(0.45))
        .padding(.top, 16)
    }
    .padding(.horizontal, 20)
    .padding(.top, 26)
    .padding(.bottom, 28)
  }
}

private struct DemoPoster: View {
  let demo: DemoDescriptor

  var body: some View {
    GeometryReader { proxy in
      ZStack(alignment: .bottomLeading) {
        Color(hex: demo.accentHex).opacity(0.16)

        Image(demo.previewName)
          .resizable()
          .scaledToFill()
          .frame(width: proxy.size.width, height: proxy.size.height)
          .clipped()

        LinearGradient(
          colors: [.clear, .black.opacity(0.12), .black.opacity(0.95)],
          startPoint: .top,
          endPoint: .bottom
        )

        VStack(alignment: .leading, spacing: 5) {
          Text(demo.category)
            .font(.system(size: 7, weight: .heavy))
            .tracking(1.5)
            .foregroundStyle(Color(hex: demo.accentHex))

          Text(demo.title)
            .font(.system(size: 16, weight: .heavy))
            .lineLimit(2)
        }
        .padding(12)

        Text(String(format: "%02d", demo.number))
          .font(.system(size: 8, weight: .heavy))
          .tracking(1.2)
          .padding(.horizontal, 8)
          .padding(.vertical, 6)
          .background(.black.opacity(0.78), in: Capsule())
          .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
          .padding(11)
      }
      .frame(width: proxy.size.width, height: proxy.size.height)
    }
    .aspectRatio(9 / 16, contentMode: .fit)
    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
  }
}

struct DemoDestinationView: View {
  let id: DemoID

  var body: some View {
    switch id {
    case .rainToFlower:
      RainToFlowerDemo()
    case .vinylRecordPlayer:
      VinylRecordPlayerDemo()
    case .listeningPulse:
      ListeningPulseDemo()
    case .stepCounter:
      StepCounterDemo()
    case .dynamicWeather:
      DynamicWeatherDemo()
    case .appleMusic:
      AppleMusicExpansionDemo()
    }
  }
}

struct DemoPlayerView: View {
  @Environment(\.dismiss) private var dismiss
  let id: DemoID

  var body: some View {
    ZStack(alignment: .topLeading) {
      DemoDestinationView(id: id)
        .containerRelativeFrame(.horizontal)
        .clipped()

      Button {
        dismiss()
      } label: {
        Image(systemName: "chevron.left")
          .font(.system(size: 16, weight: .bold))
          .frame(width: 44, height: 44)
          .background(.black.opacity(0.58), in: Circle())
          .overlay(Circle().stroke(.white.opacity(0.16)))
      }
      .buttonStyle(.plain)
      .padding(.leading, 16)
      .padding(.top, 8)
      .accessibilityLabel("Back to gallery")
    }
    .containerRelativeFrame(.horizontal)
    .toolbar(.hidden, for: .navigationBar)
    .ignoresSafeArea(edges: .bottom)
  }
}

extension Color {
  fileprivate init(hex: UInt) {
    self.init(
      red: Double((hex >> 16) & 0xFF) / 255,
      green: Double((hex >> 8) & 0xFF) / 255,
      blue: Double(hex & 0xFF) / 255
    )
  }
}
