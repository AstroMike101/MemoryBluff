import SwiftUI

@main
struct MemoryBluffApp: App {
    @StateObject private var game = GameState()
    var body: some Scene {
        WindowGroup {
            SplashView()
                .environmentObject(game)
                .preferredColorScheme(.dark)
        }
    }
}
