import SwiftUI

struct ListeningPulseDemo: View {
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @State private var startDate = Date()

  var body: some View {
    TimelineView(.animation(minimumInterval: reduceMotion ? 1.0 / 20.0 : 1.0 / 60.0)) { timeline in
      let phase = ListeningPhase(elapsed: timeline.date.timeIntervalSince(startDate))

      GeometryReader { proxy in
        ZStack {
          ListeningBackdrop(phase: phase)
            .ignoresSafeArea()

          if !reduceMotion {
            PulseField(phase: phase)
              .ignoresSafeArea()
          }

          VStack(spacing: 0) {
            ListeningHeader(hasMatch: phase.hasMatch)
              .padding(.top, 48)

            Spacer()

            ListeningOrb(phase: phase, reduceMotion: reduceMotion)

            Spacer()

            ZStack {
              ListeningStatus(phase: phase)
                .opacity(1 - phase.resultProgress)

              MatchedTrackCard(phase: phase)
                .opacity(phase.resultProgress)
                .scaleEffect(0.9 + phase.resultProgress * 0.1)
                .offset(y: (1 - phase.resultProgress) * 24)
            }
            .frame(height: 148)
            .padding(.horizontal, 24)

            Text("TAP TO LISTEN AGAIN")
              .font(.system(size: 9, weight: .heavy, design: .rounded))
              .tracking(1.9)
              .foregroundStyle(.white.opacity(0.34))
              .padding(.top, 20)
              .padding(.bottom, 34)
          }
          .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .frame(width: proxy.size.width, height: proxy.size.height)
        .contentShape(Rectangle())
        .onTapGesture { startDate = Date() }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Listening Pulse")
        .accessibilityValue(phase.accessibilityValue)
        .accessibilityHint("Tap to listen again")
        .preferredColorScheme(.dark)
      }
    }
  }
}

struct ListeningPhase: Equatable {
  enum Stage: String, Equatable {
    case idle
    case listening
    case surge
    case match
    case result
    case dissolve
  }

  static let cycleDuration = 11.0
  let elapsed: TimeInterval

  var cycleTime: Double {
    max(0, elapsed).truncatingRemainder(dividingBy: Self.cycleDuration)
  }

  var stage: Stage {
    switch cycleTime {
    case ..<0.8: .idle
    case ..<4.8: .listening
    case ..<5.8: .surge
    case ..<6.5: .match
    case ..<9.8: .result
    default: .dissolve
    }
  }

  var stageProgress: Double {
    let range: ClosedRange<Double>
    switch stage {
    case .idle: range = 0...0.8
    case .listening: range = 0.8...4.8
    case .surge: range = 4.8...5.8
    case .match: range = 5.8...6.5
    case .result: range = 6.5...9.8
    case .dissolve: range = 9.8...11
    }
    return min(max((cycleTime - range.lowerBound) / (range.upperBound - range.lowerBound), 0), 1)
  }

  var energy: Double {
    switch stage {
    case .idle: return 0.18 + sin(cycleTime * 4) * 0.04
    case .listening: return 0.42 + sin(cycleTime * 6.2) * 0.16
    case .surge: return 0.64 + listeningSmoothstep(stageProgress) * 0.36
    case .match: return 1 - stageProgress * 0.25
    case .result: return 0.26 + sin(cycleTime * 3.2) * 0.05
    case .dissolve: return 0.22 * (1 - stageProgress)
    }
  }

  var resultProgress: Double {
    switch stage {
    case .match: return listeningSmoothstep(stageProgress)
    case .result: return 1
    case .dissolve: return 1 - listeningSmoothstep(stageProgress)
    default: return 0
    }
  }

  var hasMatch: Bool {
    switch stage {
    case .match, .result, .dissolve: true
    case .idle, .listening, .surge: false
    }
  }

  var flash: Double {
    guard stage == .match else { return 0 }
    return sin(stageProgress * .pi)
  }

  var accessibilityValue: String {
    switch stage {
    case .idle: "Ready"
    case .listening, .surge: "Listening"
    case .match: "Match found"
    case .result, .dissolve: "Midnight Signals by Nova Lane"
    }
  }
}

private struct ListeningHeader: View {
  let hasMatch: Bool

  var body: some View {
    HStack {
      Text("LISTENING / PULSE")
        .font(.system(size: 9, weight: .heavy, design: .rounded))
        .tracking(1.8)
        .foregroundStyle(.white.opacity(0.48))

      Spacer()

      HStack(spacing: 7) {
        Circle()
          .fill(hasMatch ? Color.green : Color.cyan)
          .frame(width: 7, height: 7)
        Text(hasMatch ? "MATCHED" : "LIVE")
          .font(.system(size: 9, weight: .heavy, design: .rounded))
          .tracking(1.5)
      }
      .padding(.horizontal, 12)
      .padding(.vertical, 8)
      .background(.white.opacity(0.08), in: Capsule())
    }
    .frame(maxWidth: .infinity)
    .padding(.horizontal, 24)
  }
}

private struct ListeningOrb: View {
  let phase: ListeningPhase
  let reduceMotion: Bool

  var body: some View {
    ZStack {
      ForEach(0..<3, id: \.self) { index in
        Circle()
          .stroke(Color.cyan.opacity(0.12 - Double(index) * 0.025), lineWidth: 1)
          .frame(width: 210 + CGFloat(index) * 62, height: 210 + CGFloat(index) * 62)
          .scaleEffect(reduceMotion ? 1 : 0.96 + sin(phase.cycleTime * 2.4 + Double(index)) * 0.035)
      }

      Circle()
        .fill(
          RadialGradient(
            colors: [
              .white.opacity(0.92),
              Color(red: 0.16, green: 0.84, blue: 1.0),
              Color(red: 0.18, green: 0.22, blue: 0.96),
              Color(red: 0.05, green: 0.06, blue: 0.22),
            ],
            center: .topLeading,
            startRadius: 4,
            endRadius: 108
          )
        )
        .frame(width: 184, height: 184)
        .shadow(color: .cyan.opacity(0.42 + phase.flash * 0.5), radius: reduceMotion ? 12 : 46)
        .scaleEffect(reduceMotion ? 1 : 1 + phase.energy * 0.055 + phase.flash * 0.08)

      ListeningGlyph(energy: phase.energy)
        .frame(width: 76, height: 58)

      Circle()
        .stroke(.white.opacity(phase.flash * 0.9), lineWidth: 5)
        .frame(width: 190, height: 190)
        .scaleEffect(1 + phase.flash * 0.5)
    }
    .opacity(1 - (phase.stage == .dissolve ? phase.stageProgress * 0.35 : 0))
  }
}

private struct ListeningGlyph: View {
  let energy: Double

  var body: some View {
    HStack(alignment: .center, spacing: 5) {
      ForEach(0..<7, id: \.self) { index in
        let wave = (sin(Double(index) * 1.25 + energy * 13) + 1) / 2
        Capsule()
          .fill(.white)
          .frame(width: 5, height: 14 + wave * 40 * energy)
      }
    }
  }
}

private struct PulseField: View {
  let phase: ListeningPhase

  var body: some View {
    Canvas { context, size in
      let center = CGPoint(x: size.width / 2, y: size.height * 0.48)

      for index in 0..<5 {
        let offset = Double(index) / 5
        let progress = (phase.cycleTime * (0.16 + phase.energy * 0.08) + offset)
          .truncatingRemainder(dividingBy: 1)
        let radius = 92 + progress * min(size.width, size.height) * 0.48
        let rect = CGRect(
          x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
        context.opacity = (1 - progress) * (0.08 + phase.energy * 0.2)
        context.stroke(Path(ellipseIn: rect), with: .color(.cyan), lineWidth: 1.4)
      }

      for index in 0..<48 {
        let seed = Double(index) * 0.61803398875
        let angle = seed * .pi * 2 + phase.cycleTime * (index.isMultiple(of: 2) ? 0.18 : -0.12)
        let radius =
          105 + (seed.truncatingRemainder(dividingBy: 1)) * min(size.width, size.height) * 0.38
        let wobble = sin(phase.cycleTime * 2.2 + Double(index)) * 13 * phase.energy
        let point = CGPoint(
          x: center.x + cos(angle) * (radius + wobble),
          y: center.y + sin(angle) * (radius + wobble)
        )
        let size = 1.5 + Double(index % 4) * 0.7
        context.opacity = 0.12 + phase.energy * 0.42
        context.fill(
          Path(
            ellipseIn: CGRect(
              x: point.x - size / 2, y: point.y - size / 2, width: size, height: size)),
          with: .color(index.isMultiple(of: 3) ? .white : .cyan)
        )
      }
    }
  }
}

private struct ListeningStatus: View {
  let phase: ListeningPhase

  var body: some View {
    VStack(spacing: 11) {
      Text(phase.stage == .idle ? "READY" : phase.stage == .match ? "MATCH FOUND" : "LISTENING")
        .font(.system(size: 13, weight: .heavy, design: .rounded))
        .tracking(2.8)
      Text(phase.stage == .match ? "Building your result…" : "Move closer to the sound")
        .font(.system(size: 13, weight: .medium, design: .rounded))
        .foregroundStyle(.white.opacity(0.46))
      HStack(spacing: 5) {
        ForEach(0..<3, id: \.self) { index in
          Circle()
            .fill(.white.opacity(0.35 + phase.energy * 0.5))
            .frame(width: 5, height: 5)
            .scaleEffect(0.7 + sin(phase.cycleTime * 5 + Double(index) * 1.4) * 0.3)
        }
      }
    }
  }
}

private struct MatchedTrackCard: View {
  let phase: ListeningPhase

  var body: some View {
    HStack(spacing: 16) {
      ZStack {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
          .fill(
            AngularGradient(
              colors: [.cyan, .indigo, .purple, .pink, .cyan],
              center: .center,
              angle: .degrees(phase.cycleTime * 12)
            )
          )
        Image(systemName: "waveform")
          .font(.system(size: 29, weight: .heavy))
          .foregroundStyle(.white)
      }
      .frame(width: 92, height: 92)

      VStack(alignment: .leading, spacing: 6) {
        Text("MATCH FOUND")
          .font(.system(size: 8, weight: .heavy, design: .rounded))
          .tracking(1.8)
          .foregroundStyle(.cyan)
        Text("Midnight Signals")
          .font(.system(size: 20, weight: .bold, design: .rounded))
          .lineLimit(1)
          .minimumScaleFactor(0.72)
        Text("Nova Lane")
          .font(.system(size: 14, weight: .semibold, design: .rounded))
          .foregroundStyle(.white.opacity(0.48))
      }
      .frame(maxWidth: .infinity, alignment: .leading)

      Image(systemName: "arrow.up.right")
        .font(.system(size: 15, weight: .bold))
        .frame(width: 40, height: 40)
        .background(.white.opacity(0.1), in: Circle())
    }
    .padding(16)
    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 30, style: .continuous))
    .overlay(RoundedRectangle(cornerRadius: 30).stroke(.white.opacity(0.14)))
  }
}

private struct ListeningBackdrop: View {
  let phase: ListeningPhase

  var body: some View {
    ZStack {
      LinearGradient(
        colors: [
          Color(red: 0.025, green: 0.035, blue: 0.12), Color(red: 0.015, green: 0.02, blue: 0.055),
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
      )
      Circle()
        .fill(Color.cyan.opacity(0.11 + phase.energy * 0.07))
        .frame(width: 500, height: 500)
        .blur(radius: 110)
        .offset(x: -190, y: -300)
      Circle()
        .fill(Color.indigo.opacity(0.18 + phase.flash * 0.16))
        .frame(width: 450, height: 450)
        .blur(radius: 120)
        .offset(x: 210, y: 340)
      Color.white.opacity(phase.flash * 0.2)
    }
  }
}

private func listeningSmoothstep(_ value: Double) -> Double {
  let x = min(max(value, 0), 1)
  return x * x * (3 - 2 * x)
}
