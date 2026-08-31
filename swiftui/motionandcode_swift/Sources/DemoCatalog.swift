import Foundation

enum DemoID: String, CaseIterable, Identifiable, Sendable {
    case listeningPulse
    case stepCounter
    case dynamicWeather = "weather"
    case appleMusic = "appleMusic"

    var id: Self { self }
}

struct DemoDescriptor: Identifiable, Hashable, Sendable {
    let id: DemoID
    let number: Int
    let title: String
    let subtitle: String
    let category: String
    let accentHex: UInt
    let previewName: String
}

enum DemoCatalog {
    static let all: [DemoDescriptor] = [
        DemoDescriptor(
            id: .listeningPulse,
            number: 4,
            title: "Listening Pulse",
            subtitle: "Audio recognition without sound",
            category: "AUDIO",
            accentHex: 0x29DBFF,
            previewName: "PreviewListeningPulse"
        ),
        DemoDescriptor(
            id: .stepCounter,
            number: 3,
            title: "Step Counter",
            subtitle: "Ten thousand steps in motion",
            category: "FITNESS",
            accentHex: 0xBDFF61,
            previewName: "PreviewStepCounter"
        ),
        DemoDescriptor(
            id: .dynamicWeather,
            number: 2,
            title: "Dynamic Weather",
            subtitle: "A storm system drawn in motion",
            category: "ATMOSPHERE",
            accentHex: 0x7DD8FF,
            previewName: "PreviewDynamicWeather"
        ),
        DemoDescriptor(
            id: .appleMusic,
            number: 1,
            title: "Album Expansion",
            subtitle: "Compact artwork becomes a player",
            category: "MUSIC",
            accentHex: 0xFF738F,
            previewName: "PreviewAppleMusic"
        ),
    ]
}
