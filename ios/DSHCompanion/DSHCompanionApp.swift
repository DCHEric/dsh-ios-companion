/// Application entry point for the native DeepSeek Harness companion.
import SwiftUI

/// Owns the root SwiftUI scene and its shared Bridge connection state.
@main
struct DSHCompanionApp: App {
    @StateObject private var bridge = BridgeStore()

    /// Builds the app's primary window.
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(bridge)
        }
    }
}
