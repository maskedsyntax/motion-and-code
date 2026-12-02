import SwiftUI

/// An eight-second, entirely procedural garden. No random state or external assets.
struct RainToFlowerDemo: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var startDate = Date()

    private var previewTime: Double? {
        ProcessInfo.processInfo.arguments.first { $0.hasPrefix("--preview-time=") }
            .flatMap { Double($0.dropFirst("--preview-time=".count)) }
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: reduceMotion ? 1 / 20 : 1 / 60, paused: previewTime != nil)) { timeline in
            let phase = RainToFlowerPhase(elapsed: previewTime ?? timeline.date.timeIntervalSince(startDate))
            ZStack {
                LinearGradient(colors: [Color(red: 0.025, green: 0.08, blue: 0.09), Color(red: 0.018, green: 0.028, blue: 0.04)], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
                RainGarden(phase: phase, reduceMotion: reduceMotion)
                    .padding(.horizontal, 8)
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("NATURE / 140").tracking(3)
                        Spacer()
                        Image(systemName: "drop.fill").foregroundStyle(Color(red: 0.54, green: 0.86, blue: 0.88))
                    }
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.48))
                    Text("After the rain.")
                        .font(.system(size: 31, weight: .light, design: .serif))
                        .foregroundStyle(Color(red: 0.93, green: 0.92, blue: 0.84))
                    Text("A LITTLE WATER. A LITTLE WONDER.")
                        .font(.system(size: 8, weight: .medium, design: .monospaced))
                        .tracking(1.7)
                        .foregroundStyle(.white.opacity(0.28))
                    Spacer()
                    HStack(spacing: 7) {
                        Circle().fill(Color(red: 0.73, green: 0.88, blue: 0.56)).frame(width: 4, height: 4)
                        Text(phase.label).tracking(2.5)
                    }
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.65))
                    HStack {
                        Text("08 SEC / INFINITE GARDEN")
                        Spacer()
                        Text("TAP TO REPLAY")
                    }
                    .font(.system(size: 7, weight: .medium, design: .monospaced))
                    .tracking(0.8)
                    .foregroundStyle(.white.opacity(0.26))
                    .padding(.top, 12)
                }
                .padding(.horizontal, 28)
                .padding(.top, 68)
                .padding(.bottom, 28)
                .allowsHitTesting(false)
            }
            .contentShape(Rectangle())
            .onTapGesture { startDate = Date() }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Rain to flower")
            .accessibilityValue(phase.label)
            .accessibilityHint("Tap to replay the garden growing")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { startDate = Date() }
            .preferredColorScheme(.dark)
        }
    }
}

struct RainToFlowerPhase: Equatable {
    static let duration = 8.0
    let elapsed: Double
    var time: Double { elapsed.isFinite ? max(0, elapsed).truncatingRemainder(dividingBy: Self.duration) : 0 }
    var rain: Double { ramp(0.3, 0.7) * (1 - ramp(1.8, 2.4)) }
    var growth: Double { ramp(1.7, 3.3) * (1 - ramp(6.9, 7.5)) }
    var leaves: Double { ramp(2.55, 3.65) * (1 - ramp(6.9, 7.5)) }
    var drift: Double { ramp(5.9, 7.4) }
    var bloomOpacity: Double { 1 - ramp(6.7, 7.4) }
    func petal(_ index: Int) -> Double { ramp(3.25 + Double(index) * 0.07, 4.35 + Double(index) * 0.07) }
    var label: String {
        if time < 1.7 || time >= 7.5 { return "LET IT RAIN" }
        if time < 3.25 { return "ROOTED IN POSSIBILITY" }
        if time < 5.9 { return "SOMETHING BEAUTIFUL" }
        return "BEGIN AGAIN"
    }
    private func ramp(_ start: Double, _ end: Double) -> Double {
        let x = min(1, max(0, (time - start) / (end - start)))
        return x * x * (3 - 2 * x)
    }
}

private struct RainGarden: View {
    let phase: RainToFlowerPhase
    let reduceMotion: Bool
    private let mint = Color(red: 0.43, green: 0.70, blue: 0.45)
    private let gold = Color(red: 1, green: 0.72, blue: 0.36)

    var body: some View {
        Canvas { context, size in
            // Use a proportional drawing space so the flower fits every phone width.
            let scale = size.width / 390
            context.scaleBy(x: scale, y: scale)
            let height = size.height / scale
            let ground = height * 0.77
            let flowerY = ground - min(210, height * 0.30)
            let center = CGPoint(x: 195, y: flowerY)
            let visibility = phase.growth
            let growth = reduceMotion ? (visibility > 0 ? 1.0 : 0) : visibility

            let halo = Path(ellipseIn: CGRect(x: 28, y: flowerY - 160, width: 334, height: 334))
            context.fill(halo, with: .radialGradient(Gradient(colors: [gold.opacity(0.09 * phase.petal(4) * phase.bloomOpacity), .clear]), center: center, startRadius: 0, endRadius: 167))

            // Quiet stars remain fixed; moisture glints are deterministic.
            for index in 0..<38 {
                let x = Double((index * 83 + 19) % 370) + 10
                let y = height * (0.23 + Double((index * 43) % 47) / 100)
                context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: 1.3, height: 1.3)), with: .color(.white.opacity(0.07)))
            }
            let soilRect = CGRect(x: 62, y: ground - 8, width: 266, height: 27)
            context.fill(Path(ellipseIn: soilRect), with: .linearGradient(Gradient(colors: [Color(red: 0.22, green: 0.21, blue: 0.16), Color(red: 0.05, green: 0.09, blue: 0.08)]), startPoint: CGPoint(x: 195, y: ground - 8), endPoint: CGPoint(x: 195, y: ground + 19)))
            for index in 0..<32 {
                let x = 75 + Double((index * 47) % 240)
                let y = ground + Double((index * 13) % 13) - 3
                context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: 2, height: 1)), with: .color(gold.opacity(0.12)))
            }

            if !reduceMotion {
                for index in 0..<19 {
                    let travel = (phase.time * 0.92 + Double(index) * 0.137).truncatingRemainder(dividingBy: 1)
                    let x = 104 + Double((index * 31) % 183)
                    let y = ground - 320 + travel * 320
                    var drop = Path()
                    drop.move(to: CGPoint(x: x + 5, y: y - 13))
                    drop.addLine(to: CGPoint(x: x, y: y))
                    context.stroke(drop, with: .color(Color(red: 0.60, green: 0.87, blue: 0.89).opacity(phase.rain * 0.45)), style: StrokeStyle(lineWidth: 1.2, lineCap: .round))
                    let impact = max(0, (travel - 0.85) / 0.15)
                    let ripple = CGRect(x: x - impact * 15, y: ground - impact * 3, width: impact * 30, height: impact * 6)
                    context.stroke(Path(ellipseIn: ripple), with: .color(.white.opacity(phase.rain * (1 - impact) * 0.3)), lineWidth: 0.7)
                }
            } else {
                context.fill(Path(ellipseIn: soilRect), with: .color(Color.cyan.opacity(phase.rain * 0.10)))
            }

            var plant = context
            plant.opacity = reduceMotion ? visibility : 1
            var stem = Path()
            stem.move(to: CGPoint(x: 195, y: ground))
            stem.addCurve(to: CGPoint(x: 195, y: ground - (ground - flowerY) * growth), control1: CGPoint(x: 184, y: ground - 65 * growth), control2: CGPoint(x: 208, y: ground - 142 * growth))
            plant.stroke(stem, with: .linearGradient(Gradient(colors: [mint.opacity(0.35), mint]), startPoint: CGPoint(x: 195, y: ground), endPoint: center), style: StrokeStyle(lineWidth: 4, lineCap: .round))

            for index in 0..<2 {
                let side = index == 0 ? -1.0 : 1.0
                let leafY = ground - (index == 0 ? 74.0 : 120.0)
                let unfurl = reduceMotion ? 1 : phase.leaves
                var leaf = plant
                leaf.opacity *= phase.leaves
                leaf.translateBy(x: 195, y: leafY)
                leaf.scaleBy(x: side * unfurl, y: unfurl)
                var shape = Path()
                shape.move(to: .zero)
                shape.addQuadCurve(to: CGPoint(x: 72, y: -43), control: CGPoint(x: 10, y: -58))
                shape.addQuadCurve(to: .zero, control: CGPoint(x: 59, y: 6))
                leaf.fill(shape, with: .linearGradient(Gradient(colors: [mint, Color(red: 0.14, green: 0.34, blue: 0.23)]), startPoint: CGPoint(x: 30, y: -43), endPoint: .zero))
                var vein = Path()
                vein.move(to: .zero)
                vein.addQuadCurve(to: CGPoint(x: 66, y: -39), control: CGPoint(x: 33, y: -14))
                leaf.stroke(vein, with: .color(.white.opacity(0.18)), lineWidth: 0.7)
            }

            // Two staggered rings unfold; each petal has an individual departure path.
            for index in 0..<18 {
                let ring = index < 10 ? 0 : 1
                let count = ring == 0 ? 10.0 : 8.0
                let local = ring == 0 ? index : index - 10
                let opening = phase.petal(index % 10)
                let angle = Double(local) / count * .pi * 2 + (ring == 0 ? 0 : 0.3)
                let drift = reduceMotion ? 0 : phase.drift
                var petal = context
                petal.opacity = opening * phase.bloomOpacity
                let dx = cos(angle) * drift * 115 + sin(Double(index) * 2.4) * drift * 45
                let dy = sin(angle) * drift * 70 + drift * drift * 95
                petal.translateBy(x: center.x + dx, y: center.y + dy)
                petal.rotate(by: .radians(angle + drift * (index.isMultiple(of: 2) ? 0.55 : -0.65)))
                let unfold = reduceMotion ? 1 : opening
                petal.scaleBy(x: 0.25 + 0.75 * unfold, y: 0.10 + 0.90 * unfold)
                let length = ring == 0 ? 119.0 : 84.0
                let width = ring == 0 ? 40.0 : 31.0
                var shape = Path()
                shape.move(to: CGPoint(x: 0, y: 9))
                shape.addCurve(to: CGPoint(x: 0, y: -length), control1: CGPoint(x: -width, y: -20), control2: CGPoint(x: -width, y: -length + 10))
                shape.addCurve(to: CGPoint(x: 0, y: 9), control1: CGPoint(x: width, y: -length + 10), control2: CGPoint(x: width, y: -20))
                petal.fill(shape, with: .linearGradient(Gradient(colors: [Color(red: 1, green: 0.90, blue: 0.68), gold, Color(red: 0.65, green: 0.31, blue: 0.16)]), startPoint: CGPoint(x: -20, y: -length), endPoint: CGPoint(x: 15, y: 8)))
                petal.stroke(shape, with: .color(Color(red: 1, green: 0.94, blue: 0.79).opacity(0.2)), lineWidth: 0.7)
            }
            var heart = context
            heart.opacity = phase.petal(3) * phase.bloomOpacity
            heart.fill(Path(ellipseIn: CGRect(x: 173, y: flowerY - 22, width: 44, height: 44)), with: .radialGradient(Gradient(colors: [Color(red: 0.43, green: 0.22, blue: 0.10), Color(red: 0.15, green: 0.13, blue: 0.075)]), center: center, startRadius: 0, endRadius: 23))
            for index in 0..<44 {
                let angle = Double(index) * 2.39996
                let radius = sqrt(Double(index)) * 2.7
                let dot = CGRect(x: 194 + cos(angle) * radius, y: flowerY - 1 + sin(angle) * radius, width: 2, height: 2)
                heart.fill(Path(ellipseIn: dot), with: .color(gold.opacity(0.55)))
            }
        }
        .allowsHitTesting(false)
    }
}
