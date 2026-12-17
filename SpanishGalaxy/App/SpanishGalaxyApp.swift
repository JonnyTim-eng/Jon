import SwiftUI

@main
struct SpanishGalaxyApp: App {
    @StateObject private var content = ContentService.shared
    @StateObject private var progress = ProgressStore()
    @StateObject private var speech = SpeechService()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(content)
                .environmentObject(progress)
                .environmentObject(speech)
        }
    }
}
