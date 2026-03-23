import SwiftUI

struct RoleRevealView: View {
    @EnvironmentObject var game: GameState
    @State private var revealed = false
    @State private var cardFlipped = false

    private var currentPlayer: Player { game.players[game.roleRevealIndex] }
    private var isLastPlayer: Bool { game.roleRevealIndex == game.players.count - 1 }

    var body: some View {
        ZStack {
            MBBackground()
            VStack(spacing: 28) {
                Text("Round \(game.currentRound) of \(game.totalRounds)")
                    .font(.system(size: 14, weight: .bold, design: .rounded)).foregroundColor(.white.opacity(0.5)).padding(.top, 24)
                Text("Pass the phone to…").font(.system(size: 18, weight: .medium, design: .rounded)).foregroundColor(.white.opacity(0.7))
                Text(currentPlayer.name).font(.system(size: 38, weight: .black, design: .rounded)).foregroundColor(.mbYellow)
                Spacer()
                ZStack {
                    if revealed {
                        RoleCard(isLiar: currentPlayer.isLiar)
                            .rotation3DEffect(.degrees(cardFlipped ? 0 : 180), axis: (x: 0, y: 1, z: 0))
                    } else {
                        CardBack()
                    }
                }
                .frame(width: 260, height: 360)
                .animation(.spring(response: 0.55, dampingFraction: 0.75), value: cardFlipped)
                .onTapGesture { guard !revealed else { return }; withAnimation { revealed = true; cardFlipped = true } }
                if !revealed {
                    Text("Tap card to reveal your role").font(.system(size: 14, weight: .medium, design: .rounded)).foregroundColor(.white.opacity(0.45))
                }
                Spacer()
                if revealed {
                    MBButton(title: isLastPlayer ? "View Image →" : "Done – Pass Phone", style: .primary) {
                        revealed = false; cardFlipped = false; game.advanceRoleReveal()
                    }
                    .padding(.horizontal, 32).transition(.opacity.combined(with: .move(edge: .bottom)))
                }
                Spacer().frame(height: 20)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: revealed)
    }
}

private struct CardBack: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(LinearGradient(colors: [Color.mbPurple, Color.mbPurple.opacity(0.6)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .shadow(color: .black.opacity(0.4), radius: 20, y: 8)
            VStack(spacing: 12) {
                Text("🃏").font(.system(size: 72))
                Text("Tap to Reveal").font(.system(size: 18, weight: .bold, design: .rounded)).foregroundColor(.white.opacity(0.9))
                Text("Cover from others!").font(.system(size: 13, weight: .medium, design: .rounded)).foregroundColor(.white.opacity(0.5))
            }
        }
    }
}

private struct RoleCard: View {
    let isLiar: Bool
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(LinearGradient(
                    colors: isLiar ? [Color.mbOrange, Color(red: 0.9, green: 0.2, blue: 0.2)] : [Color(red: 0.1, green: 0.7, blue: 0.4), Color(red: 0.05, green: 0.5, blue: 0.3)],
                    startPoint: .topLeading, endPoint: .bottomTrailing))
                .shadow(color: (isLiar ? Color.mbOrange : Color.green).opacity(0.5), radius: 24, y: 8)
            VStack(spacing: 16) {
                Text(isLiar ? "😈" : "😇").font(.system(size: 80))
                Text(isLiar ? "YOU'RE A LIAR" : "TRUTH TELLER")
                    .font(.system(size: 22, weight: .black, design: .rounded)).foregroundColor(.white).multilineTextAlignment(.center)
                Text(isLiar ? "Blend in. Make up a believable fact about the image." : "Study the image carefully and tell the truth — but don't give away who's lying.")
                    .font(.system(size: 14, weight: .medium, design: .rounded)).foregroundColor(.white.opacity(0.85)).multilineTextAlignment(.center).padding(.horizontal, 20)
            }
        }
    }
}
