import SwiftUI

struct RootView: View {
    @EnvironmentObject var game: GameState

    var body: some View {
        ZStack {
            switch game.phase {
            case .home:
                HomeView()
                    .transition(.asymmetric(
                        insertion: .opacity,
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))
            case .setup:
                SetupView()
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            case .roleReveal:
                RoleRevealView()
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            case .imageView:
                ImageViewPhase()
                    .transition(.opacity)
            case .voting:
                VotingView()
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            case .results:
                ResultsView()
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            case .scoreboard:
                FinalScoreboardView()
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.35), value: game.phase)
    }
}
