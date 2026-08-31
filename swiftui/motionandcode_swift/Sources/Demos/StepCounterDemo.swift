import SwiftUI

struct StepCounterDemo: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var startDate = Date()

    var body: some View {
        TimelineView(.animation(minimumInterval: reduceMotion ? 1.0 / 20.0 : 1.0 / 60.0)) { timeline in
            let phase = StepCounterPhase(elapsed: timeline.date.timeIntervalSince(startDate))

            ZStack {
                StepBackground(phase: phase)
                    .ignoresSafeArea()

                if !reduceMotion {
                    FootprintTrail(phase: phase)
                        .ignoresSafeArea()
                }

                VStack(spacing: 0) {
                    StepHeader()
                        .padding(.top, 46)

                    Spacer(minLength: 28)

                    StepProgressRing(phase: phase, reduceMotion: reduceMotion)

                    StepMetrics(phase: phase)
                        .padding(.top, 34)

                    Spacer(minLength: 36)

                    Text(phase.isCelebrating ? "GOAL COMPLETE" : phase.milestoneLabel)
                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                        .tracking(2.4)
                        .foregroundStyle(phase.accent)
                        .contentTransition(.numericText())

                    Text("TAP ANYWHERE TO REPLAY")
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .tracking(1.7)
                        .foregroundStyle(.white.opacity(0.34))
                        .padding(.top, 12)
                        .padding(.bottom, 34)
                }
                .padding(.horizontal, 24)

                if phase.isCelebrating && !reduceMotion {
                    StepCelebration(phase: phase)
                        .allowsHitTesting(false)
                        .ignoresSafeArea()
                }
            }
            .contentShape(Rectangle())
            .onTapGesture { startDate = Date() }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Daily step goal")
            .accessibilityValue("\(phase.steps) of 10,000 steps")
            .accessibilityHint("Tap to replay")
            .preferredColorScheme(.dark)
        }
    }
}

struct StepCounterPhase: Equatable {
    static let startSteps = 7_240
    static let goalSteps = 10_000
    static let cycleDuration = 10.0

    let elapsed: TimeInterval

    private var cycleTime: Double {
        max(0, elapsed).truncatingRemainder(dividingBy: Self.cycleDuration)
    }

    var progress: Double {
        stepSmoothstep(min(max((cycleTime - 0.7) / 6.7, 0), 1))
    }

    var steps: Int {
        Self.startSteps + Int((Double(Self.goalSteps - Self.startSteps) * progress).rounded())
    }

    var distance: Double { 5.1 + progress * 2.0 }
    var calories: Int { 284 + Int((progress * 116).rounded()) }
    var activeFootprint: Int { min(9, Int(progress * 10)) }
    var isCelebrating: Bool { cycleTime >= 7.35 && cycleTime < 9.15 }
    var celebrationProgress: Double { min(max((cycleTime - 7.35) / 1.8, 0), 1) }

    var milestoneLabel: String {
        if steps >= 9_000 { return "FINAL STRETCH" }
        if steps >= 8_000 { return "KEEP MOVING" }
        return "DAILY PROGRESS"
    }

    var accent: Color {
        if steps >= Self.goalSteps { return Color(red: 0.74, green: 1.0, blue: 0.38) }
        if steps >= 9_000 { return Color(red: 1.0, green: 0.72, blue: 0.30) }
        return Color(red: 1.0, green: 0.46, blue: 0.36)
    }
}

private struct StepHeader: View {
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text("MOVE / 10K")
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .tracking(2.4)
                    .foregroundStyle(.white.opacity(0.48))
                Text("Tuesday, August 25")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
            }

            Spacer()

            Image(systemName: "figure.walk.motion")
                .font(.system(size: 20, weight: .bold))
                .frame(width: 46, height: 46)
                .background(.white.opacity(0.1), in: Circle())
                .overlay(Circle().stroke(.white.opacity(0.12)))
        }
    }
}

private struct StepProgressRing: View {
    let phase: StepCounterPhase
    let reduceMotion: Bool

    var body: some View {
        ZStack {
            Circle()
                .stroke(.white.opacity(0.08), lineWidth: 22)

            Circle()
                .trim(from: 0, to: max(0.012, phase.progress))
                .stroke(
                    AngularGradient(colors: [phase.accent.opacity(0.45), phase.accent, .white, phase.accent], center: .center),
                    style: StrokeStyle(lineWidth: 22, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .shadow(color: phase.accent.opacity(0.46), radius: reduceMotion ? 4 : 18)

            Circle()
                .fill(.black.opacity(0.22))
                .padding(31)
                .overlay(Circle().stroke(.white.opacity(0.08)).padding(31))

            VStack(spacing: 5) {
                Image(systemName: "shoeprints.fill")
                    .font(.system(size: 19, weight: .bold))
                    .foregroundStyle(phase.accent)
                    .rotationEffect(.degrees(-12))

                Text(phase.steps.formatted(.number.grouping(.automatic)))
                    .font(.system(size: 58, weight: .black, design: .rounded))
                    .tracking(-2.4)
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(phase.steps)))

                Text("OF 10,000 STEPS")
                    .font(.system(size: 9, weight: .heavy, design: .rounded))
                    .tracking(1.8)
                    .foregroundStyle(.white.opacity(0.42))
            }
        }
        .frame(width: 286, height: 286)
        .scaleEffect(phase.isCelebrating && !reduceMotion ? 1.035 : 1)
    }
}

private struct StepMetrics: View {
    let phase: StepCounterPhase

    var body: some View {
        HStack(spacing: 12) {
            StepMetric(icon: "location.fill", value: String(format: "%.1f", phase.distance), unit: "KM")
            StepMetric(icon: "flame.fill", value: "\(phase.calories)", unit: "KCAL")
            StepMetric(icon: "clock.fill", value: "74", unit: "MIN")
        }
    }
}

private struct StepMetric: View {
    let icon: String
    let value: String
    let unit: String

    var body: some View {
        VStack(spacing: 7) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(.white.opacity(0.48))
            Text(value)
                .font(.system(size: 19, weight: .bold, design: .rounded))
                .monospacedDigit()
                .contentTransition(.numericText())
            Text(unit)
                .font(.system(size: 8, weight: .heavy, design: .rounded))
                .tracking(1.3)
                .foregroundStyle(.white.opacity(0.36))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(.white.opacity(0.075), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(.white.opacity(0.08)))
    }
}

private struct StepBackground: View {
    let phase: StepCounterPhase

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.10, green: 0.07, blue: 0.15), Color(red: 0.025, green: 0.03, blue: 0.045)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Circle()
                .fill(phase.accent.opacity(0.16))
                .frame(width: 420, height: 420)
                .blur(radius: 90)
                .offset(x: -170, y: -330)
            Circle()
                .fill(Color(red: 0.34, green: 0.25, blue: 0.94).opacity(0.12))
                .frame(width: 360, height: 360)
                .blur(radius: 100)
                .offset(x: 190, y: 330)
        }
    }
}

private struct FootprintTrail: View {
    let phase: StepCounterPhase

    var body: some View {
        GeometryReader { proxy in
            ForEach(0..<10, id: \.self) { index in
                let fraction = Double(index) / 9
                let x = proxy.size.width * (0.11 + 0.78 * fraction)
                let y = proxy.size.height * (0.83 - 0.66 * fraction) + sin(fraction * .pi * 3) * 24

                Image(systemName: "shoeprints.fill")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(phase.accent.opacity(index <= phase.activeFootprint ? 0.2 : 0.035))
                    .rotationEffect(.degrees(index.isMultiple(of: 2) ? -24 : 18))
                    .scaleEffect(index == phase.activeFootprint ? 1.35 : 1)
                    .position(x: x, y: y)
            }
        }
    }
}

private struct StepCelebration: View {
    let phase: StepCounterPhase

    var body: some View {
        Canvas { context, size in
            for index in 0..<34 {
                let angle = Double(index) / 34 * .pi * 2
                let stagger = Double(index % 6) * 0.035
                let travel = stepSmoothstep(min(max((phase.celebrationProgress - stagger) / 0.7, 0), 1))
                let radius = 45 + travel * min(size.width, size.height) * 0.42
                let point = CGPoint(
                    x: size.width / 2 + cos(angle) * radius,
                    y: size.height * 0.47 + sin(angle) * radius
                )
                let particle = Path(ellipseIn: CGRect(x: point.x - 3, y: point.y - 3, width: 6, height: 6))
                context.opacity = max(0, 1 - phase.celebrationProgress)
                context.fill(particle, with: .color(index.isMultiple(of: 2) ? phase.accent : .white))
            }
        }
    }
}

private func stepSmoothstep(_ value: Double) -> Double {
    let x = min(max(value, 0), 1)
    return x * x * (3 - 2 * x)
}
