import SwiftUI

struct ResultsView: View {
    @EnvironmentObject var game: GameState

    private var accusedIsLiar: Bool {
        guard let idx = game.accusedPlayerIndex else { return false }
        return game.players[idx].isLiar
    }
    private var liarSurvived: Bool { game.accusedPlayerIndex == nil || !accusedIsLiar }

    var body: some View {
        ZStack {
            MBBackground()
            VStack(spacing: 22) {
                Spacer().frame(height: 12)
                VStack(spacing: 8) {
                    Text(liarSurvived ? "😈" : "🎉").font(.system(size: 72))
                    Text(liarSurvived ? "Liar Escaped!" : "Liar Caught!").font(.system(size: 34, weight: .black, design: .rounded)).foregroundColor(liarSurvived ? .mbOrange : .mbYellow)
                    if let accused = game.accusedPlayerIndex {
                        Text("\(game.players[accused].name) was accused…").font(.system(size: 15, weight: .medium, design: .rounded)).foregroundColor(.white.opacity(0.65))
                    } else {
                        Text("No one was accused.").font(.system(size: 15, weight: .medium, design: .rounded)).foregroundColor(.white.opacity(0.65))
                    }
                }.padding(.top, 8)

                VStack(alignment: .leading, spacing: 8) {
                    Text("The Liar\(game.liars.count > 1 ? "s Were" : " Was")…")
                        .font(.system(size: 13, weight: .bold, design: .rounded)).foregroundColor(.white.opacity(0.45)).textCase(.uppercase).tracking(1)
                    ForEach(game.liars) { liar in
                        HStack(spacing: 12) {
                            Text("😈")
                            Text(liar.name).font(.system(size: 18, weight: .bold, design: .rounded)).foregroundColor(.mbOrange)
                            Spacer()
                            Text(liarSurvived ? "+2 pts" : "0 pts").font(.system(size: 14, weight: .bold, design: .rounded)).foregroundColor(liarSurvived ? .mbYellow : .white.opacity(0.4))
                        }
                        .padding(12).background(Color.mbOrange.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
                    }
                }
                .padding(16).background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 18)).padding(.horizontal, 22)

                if game.drinkingMode {
                    HStack(spacing: 10) {
                        Text("🍺").font(.title2)
                        Text(game.drinkingVerdict).font(.system(size: 15, weight: .semibold, design: .rounded)).foregroundColor(.white.opacity(0.9))
                        Spacer()
                    }
                    .padding(14).background(Color.mbPurple.opacity(0.3), in: RoundedRectangle(cornerRadius: 14)).padding(.horizontal, 22)
                }

                ScoreboardStrip().padding(.horizontal, 22)
                Spacer()

                VStack(spacing: 12) {
                    if game.isLastRound {
                        MBButton(title: "Final Scores 🏆", style: .primary) { game.endGame() }
                    } else {
                        MBButton(title: "Next Round →", style: .primary) { game.nextRound() }
                        Text("Round \(game.currentRound) of \(game.totalRounds)").font(.system(size: 13, weight: .medium, design: .rounded)).foregroundColor(.white.opacity(0.4))
                    }
                }
                .padding(.horizontal, 32).padding(.bottom, 28)
            }
        }
    }
}

struct ScoreboardStrip: View {
    @EnvironmentObject var game: GameState
    var sortedPlayers: [Player] { game.players.sorted { $0.score > $1.score } }
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Scores").font(.system(size: 13, weight: .bold, design: .rounded)).foregroundColor(.white.opacity(0.45)).textCase(.uppercase).tracking(1)
            ForEach(Array(sortedPlayers.enumerated()), id: \.element.id) { rank, player in
                HStack {
                    Text("\(rank + 1)").font(.system(size: 13, weight: .black, design: .rounded)).foregroundColor(.white.opacity(0.35)).frame(width: 22)
                    Text(player.name).font(.system(size: 16, weight: .semibold, design: .rounded)).foregroundColor(.white)
                    Spacer()
                    Text("\(player.score) pt\(player.score == 1 ? "" : "s")").font(.system(size: 16, weight: .black, design: .rounded)).foregroundColor(rank == 0 ? .mbYellow : .white.opacity(0.7))
                }
                .padding(.vertical, 6).padding(.horizontal, 10)
                .background(rank == 0 ? Color.mbYellow.opacity(0.1) : Color.clear, in: RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding(16).background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 18))
    }
}

struct FinalScoreboardView: View {
    @EnvironmentObject var game: GameState
    var sortedPlayers: [Player] { game.players.sorted { $0.score > $1.score } }

    var body: some View {
        ZStack {
            MBBackground()
            VStack(spacing: 24) {
                Spacer()
                Text("🏆").font(.system(size: 72))
                Text("Game Over!").font(.system(size: 36, weight: .black, design: .rounded)).foregroundColor(.mbYellow)
                if let w = sortedPlayers.first {
                    Text("\(w.name) wins!").font(.system(size: 22, weight: .bold, design: .rounded)).foregroundColor(.white.opacity(0.85))
                }
                VStack(spacing: 0) {
                    ForEach(Array(sortedPlayers.enumerated()), id: \.element.id) { rank, player in
                        HStack {
                            Text(rank == 0 ? "🥇" : rank == 1 ? "🥈" : rank == 2 ? "🥉" : "\(rank+1).").font(.title3).frame(width: 32)
                            Text(player.name).font(.system(size: 17, weight: .semibold, design: .rounded)).foregroundColor(.white)
                            Spacer()
                            Text("\(player.score) pts").font(.system(size: 17, weight: .black, design: .rounded)).foregroundColor(rank == 0 ? .mbYellow : .white.opacity(0.65))
                        }
                        .padding(.horizontal, 16).padding(.vertical, 12)
                        if rank < sortedPlayers.count - 1 { Divider().background(Color.white.opacity(0.1)) }
                    }
                }
                .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 18)).padding(.horizontal, 24)
                Spacer()
                VStack(spacing: 12) {
                    MBButton(title: "Play Again 🎲", style: .primary) {
                        for i in game.players.indices { game.players[i].score = 0 }
                        game.currentRound = 1; game.startRound()
                    }
                    MBButton(title: "Main Menu", style: .secondary) { game.resetToHome() }
                }
                .padding(.horizontal, 32).padding(.bottom, 32)
            }
        }
    }
}
