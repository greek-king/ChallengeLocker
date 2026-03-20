import SwiftUI

@main
struct ChallengeLockerApp: App {
    @StateObject private var appStore = AppStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appStore)
                .preferredColorScheme(.dark)
        }
    }
}
