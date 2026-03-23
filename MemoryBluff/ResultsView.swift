import SwiftUI

// MARK: - Results
struct ResultsView: View {
    @EnvironmentObject var game: GameState
    @State private var showConfetti = false
    @State private var headerScale: CGFloat = 0.6
    @State private var headerOpacity: CGFloat = 0
    @State private var contentAppeared = false

    private var accusedIsLiar: Bool {
        guard let idx = game.accusedPlayerIndex else { return false }
        return game.players[idx].isLiar
    }
    private var liarSurvived: Bool { game.accusedPlayerIndex == nil || !accusedIsLiar }

    var body: some View {
        ZStack {
            MBBackground()

            if showConfetti && !liarSurvived { ConfettiView() }

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    Spacer().frame(height: 16)

                    // ── Verdict ────────────────────────────
                    VStack(spacing: 10) {
                        Text(liarSurvived ? "😈" : "🎉")
                            .font(.system(size: 80))
                            .scaleEffect(headerScale)
                            .shadow(color: (liarSurvived ? Color.mbOrange : Color.mbYellow).opacity(0.5), radius: 20)

                        Text(liarSurvived ? "Liar Escaped!" : "Liar Caught!")
                            .font(.system(size: 36, weight: .black, design: .rounded))
                            .foregroundStyle(LinearGradient(
                                colors: liarSurvived ? [.mbOrange, .mbPink] : [.mbYellow, .green],
                                startPoint: .leading, endPoint: .trailing
                            ))
                            .shadow(color: (liarSurvived ? Color.mbOrange : Color.mbYellow).opacity(0.3), radius: 10)

                        if let accused = game.accusedPlayerIndex {
                            HStack(spacing: 6) {
                                Text(accusedIsLiar ? "✅" : "❌")
                                Text("\(game.players[accused].name) was accused")
                                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                                    .foregroundColor(.white.opacity(0.6))
                            }
                        } else {
                            Text("No accusation was made")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.5))
                        }
                    }
                    .scaleEffect(headerScale)
                    .opacity(headerOpacity)

                    // ── Liar reveal ────────────────────────
                    VStack(alignment: .leading, spacing: 10) {
                        SectionLabel("The Liar\(game.liars.count > 1 ? "s" : "") revealed")
                            .padding(.horizontal, 4)

                        ForEach(game.liars) { liar in
                            HStack(spacing: 14) {
                                ZStack {
                                    Circle()
                                        .fill(LinearGradient(colors: [.mbOrange, .mbPink], startPoint: .topLeading, endPoint: .bottomTrailing))
                                        .frame(width: 44, height: 44)
                                    Text("😈").font(.system(size: 22))
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(liar.name)
                                        .font(.system(size: 17, weight: .bold, design: .rounded))
                                        .foregroundColor(.white)
                                    Text("was the liar all along")
                                        .font(.system(size: 12, weight: .medium, design: .rounded))
                                        .foregroundColor(.white.opacity(0.45))
                                }
                                Spacer()
                                Text(liarSurvived ? "+2 pts" : "0 pts")
                                    .font(.system(size: 16, weight: .black, design: .rounded))
                                    .foregroundColor(liarSurvived ? .mbYellow : .white.opacity(0.3))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background((liarSurvived ? Color.mbYellow : Color.white).opacity(0.08), in: Capsule())
                            }
                            .padding(14)
                            .background(Color.mbOrange.opacity(0.1), in: RoundedRectangle(cornerRadius: 16))
                            .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Color.mbOrange.opacity(0.25), lineWidth: 1))
                        }
                    }
                    .padding(16)
                    .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20))
                    .padding(.horizontal, 20)
                    .opacity(contentAppeared ? 1 : 0)
                    .offset(y: contentAppeared ? 0 : 20)

                    // ── Drinking penalty ───────────────────
                    if game.drinkingMode {
                        HStack(spacing: 12) {
                            Text("🍺").font(.system(size: 28))
                            Text(game.drinkingVerdict)
                                .font(.system(size: 15, weight: .bold, design: .rounded))
                                .foregroundColor(.white.opacity(0.9))
                            Spacer()
                        }
                        .padding(16)
                        .background(Color.mbPurple.opacity(0.25), in: RoundedRectangle(cornerRadius: 16))
                        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Color.mbPurple.opacity(0.4), lineWidth: 1))
                        .padding(.horizontal, 20)
                        .opacity(contentAppeared ? 1 : 0)
                        .offset(y: contentAppeared ? 0 : 20)
                    }

                    // ── Scoreboard ─────────────────────────
                    ScoreboardStrip()
                        .padding(.horizontal, 20)
                        .opacity(contentAppeared ? 1 : 0)
                        .offset(y: contentAppeared ? 0 : 20)

                    Spacer().frame(height: 100)
                }
            }

            // ── Floating bottom button ─────────────────
            VStack {
                Spacer()
                VStack(spacing: 8) {
                    if game.isLastRound {
                        MBButton(title: "Final Scores 🏆", style: .primary) { game.endGame() }
                    } else {
                        MBButton(title: "Next Round", style: .primary, icon: "arrow.right") { game.nextRound() }
                        Text("Round \(game.currentRound) of \(game.totalRounds)")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.3))
                    }
                }
                .padding(.horizontal, 28)
                .padding(.vertical, 20)
                .background(
                    LinearGradient(colors: [Color.mbBgBottom, Color.mbBgBottom.opacity(0)], startPoint: .bottom, endPoint: .top)
                        .ignoresSafeArea()
                )
            }
        }
        .onAppear {
            Haptics.notification(liarSurvived ? .error : .success)
            AudioManager.shared.play("reveal_sting")
            if !liarSurvived { AudioManager.shared.play("confetti_pop", volume: 0.6) }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                headerScale = 1; headerOpacity = 1
            }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.25)) {
                contentAppeared = true
            }
            if !liarSurvived {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { showConfetti = true }
            }
        }
    }
}

// MARK: - Scoreboard Strip
struct ScoreboardStrip: View {
    @EnvironmentObject var game: GameState
    var sorted: [Player] { game.players.sorted { $0.score > $1.score } }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel("Standings")
            ForEach(Array(sorted.enumerated()), id: \.element.id) { rank, player in
                HStack(spacing: 12) {
                    Text(rank == 0 ? "🥇" : rank == 1 ? "🥈" : rank == 2 ? "🥉" : "\(rank+1)")
                        .font(.system(size: 18))
                        .frame(width: 28)
                    Text(player.name)
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                    Spacer()

                    // Mini score bar
                    let maxScore = max(sorted.first?.score ?? 1, 1)
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.white.opacity(0.08)).frame(width: 60, height: 6)
                        Capsule()
                            .fill(rank == 0 ? Color.mbYellow : Color.white.opacity(0.35))
                            .frame(width: 60 * CGFloat(player.score) / CGFloat(maxScore), height: 6)
                    }

                    Text("\(player.score)")
                        .font(.system(size: 16, weight: .black, design: .rounded))
                        .foregroundColor(rank == 0 ? .mbYellow : .white.opacity(0.6))
                        .frame(width: 28, alignment: .trailing)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(rank == 0 ? Color.mbYellow.opacity(0.08) : Color.clear, in: RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding(16)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(.white.opacity(0.08), lineWidth: 1))
    }
}

// MARK: - Final Scoreboard
struct FinalScoreboardView: View {
    @EnvironmentObject var game: GameState
    @State private var appeared = false
    @State private var showConfetti = false

    var sorted: [Player] { game.players.sorted { $0.score > $1.score } }

    var body: some View {
        ZStack {
            MBBackground()
            if showConfetti { ConfettiView() }

            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: 8) {
                    Text("🏆")
                        .font(.system(size: 80))
                        .scaleEffect(appeared ? 1 : 0.4)
                        .opacity(appeared ? 1 : 0)
                        .animation(.spring(response: 0.55, dampingFraction: 0.6).delay(0.05), value: appeared)

                    Text("Game Over")
                        .font(.system(size: 38, weight: .black, design: .rounded))
                        .foregroundStyle(LinearGradient(colors: [.mbYellow, .mbOrange], startPoint: .leading, endPoint: .trailing))

                    if let w = sorted.first {
                        Text("\(w.name) wins! 🎉")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                .padding(.bottom, 32)

                // Full scoreboard
                VStack(spacing: 0) {
                    ForEach(Array(sorted.enumerated()), id: \.element.id) { rank, player in
                        HStack(spacing: 14) {
                            Text(rank == 0 ? "🥇" : rank == 1 ? "🥈" : rank == 2 ? "🥉" : "\(rank+1).")
                                .font(.system(size: 22))
                                .frame(width: 34)
                            Text(player.name)
                                .font(.system(size: 17, weight: .semibold, design: .rounded))
                                .foregroundColor(.white)
                            Spacer()
                            Text("\(player.score) pts")
                                .font(.system(size: 18, weight: .black, design: .rounded))
                                .foregroundColor(rank == 0 ? .mbYellow : .white.opacity(0.55))
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 14)
                        .background(rank == 0 ? Color.mbYellow.opacity(0.08) : Color.clear)
                        .offset(x: appeared ? 0 : 60)
                        .opacity(appeared ? 1 : 0)
                        .animation(.spring(response: 0.45, dampingFraction: 0.7).delay(0.1 + Double(rank) * 0.07), value: appeared)

                        if rank < sorted.count - 1 {
                            Divider().background(Color.white.opacity(0.08)).padding(.horizontal, 16)
                        }
                    }
                }
                .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 22))
                .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(.white.opacity(0.1), lineWidth: 1))
                .padding(.horizontal, 24)

                Spacer()

                VStack(spacing: 12) {
                    MBButton(title: "Play Again", style: .primary, icon: "arrow.clockwise") {
                        Haptics.impact(.medium)
                        for i in game.players.indices { game.players[i].score = 0 }
                        game.currentRound = 1
                        game.startRound()
                    }
                    MBButton(title: "Main Menu", style: .ghost) {
                        game.resetToHome()
                    }
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            appeared = true
            Haptics.notification(.success)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { showConfetti = true }
        }
    }
}
