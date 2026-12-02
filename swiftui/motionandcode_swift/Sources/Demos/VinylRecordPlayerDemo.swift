import SwiftUI

/// A silent, procedural record player. The clock can be frozen at any point in its loop.
struct VinylRecordPlayerDemo: View {
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @State private var playback = VinylPlayback()
  private let cream = Color(red: 0.94, green: 0.87, blue: 0.72)
  private var previewTime: Double? {
    ProcessInfo.processInfo.arguments.first(where: { $0.hasPrefix("--preview-time=") })
      .flatMap { Double($0.dropFirst("--preview-time=".count)) }
  }

  var body: some View {
    TimelineView(.animation(minimumInterval: reduceMotion ? 0.1 : 1 / 60)) { timeline in
      let phase = VinylPhase(elapsed: previewTime ?? playback.elapsed(at: timeline.date))
      GeometryReader { geometry in
        ZStack {
          Color(red: 0.055, green: 0.061, blue: 0.058).ignoresSafeArea()
          RadialGradient(colors: [cream.opacity(0.12), .clear], center: .center,
            startRadius: 20, endRadius: 350).ignoresSafeArea()
          VStack(spacing: 0) {
            HStack {
              Text("THE LISTENING ROOM").tracking(2.5)
              Spacer()
              Image(systemName: "waveform")
            }
            .font(.system(size: 10, weight: .semibold, design: .monospaced))
            .foregroundStyle(cream.opacity(0.65))
            .padding(.top, 68)

            HStack(alignment: .firstTextBaseline) {
              Text("Slow Sundays").font(.system(size: 37, weight: .regular, design: .serif))
              Spacer()
              Text("VOL. 01").font(.system(size: 10, design: .monospaced))
            }
            .foregroundStyle(cream)
            .padding(.top, 26)

            Spacer(minLength: 12)
            VinylTurntable(phase: phase, reduceMotion: reduceMotion)
              .frame(width: 340, height: 350)
              .scaleEffect(min(1, (geometry.size.width - 28) / 340))
              .frame(maxWidth: .infinity)
              .accessibilityHidden(true)
            Spacer(minLength: 12)

            HStack(alignment: .top) {
              VStack(alignment: .leading, spacing: 8) {
                Text("Golden hour").font(.system(size: 27, design: .serif))
                Text("THE ANALOG SESSIONS / SIDE A")
                  .font(.system(size: 9, design: .monospaced)).tracking(1.3)
                  .foregroundStyle(cream.opacity(0.45))
              }
              Spacer()
              Text("33⅓").font(.system(size: 24, design: .serif))
                .foregroundStyle(cream.opacity(0.6))
            }.foregroundStyle(cream)
            .padding(.bottom, 25)

            HStack(spacing: 16) {
              Circle().fill(playback.isPlaying ? Color.orange : cream.opacity(0.3))
                .frame(width: 6, height: 6)
              Text(playback.isPlaying ? phase.status : "PAUSED")
                .font(.system(size: 9, design: .monospaced)).tracking(1.6)
                .foregroundStyle(cream.opacity(0.65))
              Spacer()
              Button {
                playback.toggle(at: Date())
              } label: {
                Image(systemName: playback.isPlaying ? "pause.fill" : "play.fill")
                  .font(.system(size: 18))
                  .foregroundStyle(Color(red: 0.08, green: 0.09, blue: 0.08))
                  .frame(width: 58, height: 58)
                  .background(cream, in: Circle())
              }
              .accessibilityLabel(playback.isPlaying ? "Pause record" : "Play record")
            }
            .padding(.top, 20)
            .overlay(alignment: .top) { Rectangle().fill(cream.opacity(0.15)).frame(height: 1) }
            .padding(.bottom, 30)
          }
          .padding(.horizontal, 28)
          .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .preferredColorScheme(.dark)
      }
    }
  }
}

struct VinylPlayback {
  private(set) var isPlaying = true
  private var origin: Date
  private var accumulated: TimeInterval = 0

  init(startDate: Date = Date()) { origin = startDate }

  func elapsed(at date: Date) -> TimeInterval {
    accumulated + (isPlaying ? max(0, date.timeIntervalSince(origin)) : 0)
  }

  mutating func toggle(at date: Date) {
    if isPlaying { accumulated = elapsed(at: date) }
    origin = date
    isPlaying.toggle()
  }
}

struct VinylPhase {
  static let cycleDuration = 8.0
  let elapsed: TimeInterval
  var time: Double { max(0, elapsed).truncatingRemainder(dividingBy: Self.cycleDuration) }
  private func progress(_ start: Double, _ end: Double) -> Double {
    let x = min(1, max(0, (time - start) / (end - start)))
    return x * x * (3 - 2 * x)
  }
  var placement: Double { progress(0.4, 2) * (1 - progress(6.9, 7.8)) }
  var sleeveReveal: Double { progress(0.2, 1.6) * (1 - progress(6.9, 7.8)) }
  var tonearm: Double { progress(2, 2.7) * (1 - progress(6.1, 6.8)) }
  // Two full revolutions end at the starting orientation before returning to the sleeve.
  var rotation: Double { 720 * progress(2.5, 6.2) }
  var status: String {
    switch time {
    case ..<2: "CUEING THE RECORD"
    case ..<2.7: "LOWERING THE NEEDLE"
    case ..<6.1: "NOW SPINNING"
    default: "ONE MORE TIME"
    }
  }
}

private struct VinylTurntable: View {
  let phase: VinylPhase
  let reduceMotion: Bool
  private let warm = Color(red: 0.91, green: 0.55, blue: 0.28)

  var body: some View {
    let placement = reduceMotion ? 1 : phase.placement
    ZStack {
      RoundedRectangle(cornerRadius: 23)
        .fill(LinearGradient(colors: [Color(white: 0.2), Color(white: 0.11)],
          startPoint: .topLeading, endPoint: .bottomTrailing))
        .overlay { RoundedRectangle(cornerRadius: 23).stroke(.white.opacity(0.11)) }
        .frame(width: 332, height: 278)
        .shadow(color: .black.opacity(0.65), radius: 20, y: 20)
        .offset(y: 28)

      Circle().fill(Color.black).frame(width: 246, height: 246)
        .overlay { Circle().stroke(Color(white: 0.33), lineWidth: 7) }
        .offset(x: -25, y: 20)

      VinylDisc(rotation: reduceMotion ? 0 : phase.rotation)
        .frame(width: 230, height: 230)
        .scaleEffect(0.83 + placement * 0.17)
        .rotation3DEffect(.degrees((1 - placement) * 18), axis: (x: 1, y: 0, z: 0))
        .offset(x: -25 - (1 - placement) * 53, y: 20 - (1 - placement) * 83)
        .shadow(color: .black.opacity(0.7), radius: 10, y: 12)

      VinylSleeve()
        .frame(width: 204, height: 204)
        .rotationEffect(.degrees(-12))
        .offset(x: -76 - phase.sleeveReveal * 125, y: -63 - phase.sleeveReveal * 55)
        .opacity(reduceMotion ? 0 : 1 - phase.sleeveReveal)

      Circle().fill(Color(white: 0.75)).frame(width: 7, height: 7)
        .offset(x: -25, y: 20).opacity(placement)

      VinylTonearm()
        .frame(width: 70, height: 174)
        .rotationEffect(.degrees((reduceMotion ? 1 : phase.tonearm) * 28), anchor: .init(x: 0.5, y: 0.1))
        .offset(x: 112, y: -1)

      HStack(spacing: 6) {
        Circle().fill(warm).frame(width: 4, height: 4)
        Text("ANALOG / 01").font(.system(size: 7, design: .monospaced)).tracking(1.5)
          .foregroundStyle(.white.opacity(0.4))
      }.offset(x: -81, y: 151)
      RoundedRectangle(cornerRadius: 3).fill(Color(white: 0.4)).frame(width: 28, height: 9)
        .offset(x: 122, y: 144)
    }
  }
}

private struct VinylDisc: View {
  let rotation: Double
  var body: some View {
    ZStack {
      Circle().fill(Color(white: 0.035))
      ForEach(0..<25, id: \.self) { index in
        Circle().stroke(.white.opacity(index.isMultiple(of: 3) ? 0.11 : 0.035), lineWidth: 0.7)
          .padding(CGFloat(5 + index * 3))
      }
      Circle().fill(AngularGradient(
        colors: [.clear, .white.opacity(0.19), .clear, .clear, .white.opacity(0.12), .clear],
        center: .center)).padding(4)
      Circle().fill(Color(red: 0.78, green: 0.38, blue: 0.2)).frame(width: 76, height: 76)
      Circle().stroke(.black.opacity(0.16), lineWidth: 1).frame(width: 64, height: 64)
      VStack(spacing: 4) {
        Text("SLOW").tracking(2)
        Text("SUNDAYS").tracking(1)
        Rectangle().fill(.black.opacity(0.4)).frame(width: 23, height: 1)
        Text("SIDE A • 33⅓").font(.system(size: 4, design: .monospaced))
      }.font(.system(size: 7, weight: .heavy, design: .serif)).foregroundStyle(.black.opacity(0.7))
      Circle().fill(Color(white: 0.06)).frame(width: 7, height: 7)
    }.rotationEffect(.degrees(rotation))
  }
}

private struct VinylSleeve: View {
  var body: some View {
    ZStack {
      Rectangle().fill(Color(red: 0.85, green: 0.78, blue: 0.61))
      Circle().fill(Color(red: 0.72, green: 0.32, blue: 0.18)).frame(width: 136, height: 136)
      ForEach(0..<8, id: \.self) { index in
        Rectangle().fill(Color(red: 0.85, green: 0.78, blue: 0.61))
          .frame(height: 4).offset(y: CGFloat(index * 15 - 35))
      }
      VStack {
        Text("SLOW SUNDAYS").font(.system(size: 15, weight: .bold, design: .serif)).tracking(2)
        Spacer()
        Text("THE ANALOG SESSIONS").font(.system(size: 6, design: .monospaced)).tracking(2)
      }.foregroundStyle(Color(white: 0.12)).padding(17)
    }.shadow(color: .black.opacity(0.45), radius: 14, y: 8)
  }
}

private struct VinylTonearm: View {
  var body: some View {
    ZStack(alignment: .top) {
      Path { path in
        path.move(to: CGPoint(x: 35, y: 17))
        path.addLine(to: CGPoint(x: 35, y: 115))
        path.addLine(to: CGPoint(x: 18, y: 151))
      }.stroke(LinearGradient(colors: [Color(white: 0.4), .white, Color(white: 0.45)],
        startPoint: .leading, endPoint: .trailing), style: StrokeStyle(lineWidth: 7, lineCap: .round))
      Circle().fill(Color(white: 0.1)).frame(width: 34, height: 34)
        .overlay { Circle().stroke(Color(white: 0.5), lineWidth: 3) }
      Circle().fill(Color(white: 0.65)).frame(width: 11, height: 11).offset(y: 11)
      RoundedRectangle(cornerRadius: 3).fill(Color(white: 0.8))
        .frame(width: 14, height: 27).rotationEffect(.degrees(25)).offset(x: -19, y: 140)
    }.shadow(color: .black.opacity(0.8), radius: 3, x: 3, y: 6)
  }
}
