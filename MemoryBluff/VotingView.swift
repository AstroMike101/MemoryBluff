import SwiftUI

struct VotingView: View {
    @EnvironmentObject var game: GameState
    @State private var selectedIndex: Int? = nil
    @State private var confirmShown = false

    var body: some View {
        ZStack {
            MBBackground()
            VStack(spacing: 0) {
                VStack(spacing: 6) {
                    Text("Round \(game.currentRound) of \(game.totalRounds)")
                        .font(.system(size: 13, weight: .bold, design: .rounded)).foregroundColor(.white.opacity(0.4)).textCase(.uppercase).tracking(1).padding(.top, 28)
                    Text("Who's Bluffing? 🕵️").font(.system(size: 32, weight: .black, design: .rounded)).foregroundColor(.mbYellow)
                }.padding(.bottom, 8)

                HStack(alignment: .top, spacing: 12) {
                    Text("🗣️").font(.title2)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Discuss as a group").font(.system(size: 15, weight: .bold, design: .rounded)).foregroundColor(.white)
                        Text("Go around, share what you saw, call each other out. When everyone agrees, tap the person you want to accuse.")
                            .font(.system(size: 13, weight: .medium, design: .rounded)).foregroundColor(.white.opacity(0.65)).fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(14).background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 16)).padding(.horizontal, 20).padding(.vertical, 12)

                ScrollView {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                        ForEach(game.players.indices, id: \.self) { i in
                            PlayerAccuseCard(name: game.players[i].name, isSelected: selectedIndex == i) {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { selectedIndex = selectedIndex == i ? nil : i }
                            }
                        }
                    }
                    .padding(.horizontal, 20).padding(.bottom, 8)
                }

                VStack(spacing: 10) {
                    if let idx = selectedIndex {
                        MBButton(title: "Accuse \(game.players[idx].name)! 👆", style: .danger) { confirmShown = true }
                            .transition(.scale.combined(with: .opacity))
                    } else {
                        Text("Tap a player to select them").font(.system(size: 14, weight: .medium, design: .rounded)).foregroundColor(.white.opacity(0.3)).frame(maxWidth: .infinity).padding(.vertical, 16)
                    }
                    Button { game.revealResults(accusedIndex: nil) } label: {
                        Text("No one — just reveal results").font(.system(size: 14, weight: .semibold, design: .rounded)).foregroundColor(.white.opacity(0.35))
                    }
                }
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selectedIndex)
                .padding(.horizontal, 28).padding(.bottom, 28).padding(.top, 8)
            }
        }
        .confirmationDialog(selectedIndex != nil ? "Accuse \(game.players[selectedIndex!].name)?" : "", isPresented: $confirmShown, titleVisibility: .visible) {
            Button("Yes, that's our pick!", role: .destructive) { game.revealResults(accusedIndex: selectedIndex) }
            Button("Cancel", role: .cancel) {}
        } message: { Text("Make sure the whole group agrees before locking it in.") }
    }
}

private struct PlayerAccuseCard: View {
    let name: String; let isSelected: Bool; let action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                ZStack {
                    Circle().fill(isSelected ? Color.mbOrange : Color.white.opacity(0.12)).frame(width: 56, height: 56)
                    Text(String(name.prefix(1)).uppercased()).font(.system(size: 24, weight: .black, design: .rounded)).foregroundColor(.white)
                }
                Text(name).font(.system(size: 15, weight: .bold, design: .rounded)).foregroundColor(.white).lineLimit(1)
                Text(isSelected ? "THE PICK" : " ").font(.system(size: 10, weight: .black, design: .rounded)).foregroundColor(.mbOrange).tracking(1.5)
            }
            .padding(.vertical, 16).frame(maxWidth: .infinity)
            .background(RoundedRectangle(cornerRadius: 18).fill(isSelected ? Color.mbOrange.opacity(0.18) : Color.white.opacity(0.07)).overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(isSelected ? Color.mbOrange : Color.clear, lineWidth: 2)))
            .scaleEffect(isSelected ? 1.04 : 1.0)
        }
    }
}
