import SwiftUI

@main
struct MotionAndCodeSwiftApp: App {
  var body: some Scene {
    WindowGroup {
      MotionAndCodeRootView()
        .preferredColorScheme(.dark)
    }
  }
}

private struct MotionAndCodeRootView: View {
  private var requestedDemo: DemoID? {
    ProcessInfo.processInfo.arguments
      .first(where: { $0.hasPrefix("--demo=") })
      .flatMap { DemoID(rawValue: String($0.dropFirst("--demo=".count))) }
  }

  var body: some View {
    if let requestedDemo {
      if ProcessInfo.processInfo.arguments.contains(where: { $0.hasPrefix("--preview-time=") || $0 == "--record" }) {
        DemoDestinationView(id: requestedDemo)
      } else {
        DemoPlayerView(id: requestedDemo)
      }
    } else {
      DemoGalleryView()
    }
  }
}
