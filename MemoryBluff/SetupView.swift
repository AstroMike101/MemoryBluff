// SetupView.swift
// Memory Bluff – Game setup screen

import SwiftUI

struct SetupView: View {
    @EnvironmentObject var game: GameState
    @FocusState private var focusedField: Int?

    private var maxLiars: Int { max(1, game.playerNames.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }.count - 1) }
    private var validPlayerCount: Int { game.playerNames.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }.count }
    private var canStart: Bool { validPlayerCount >= 3 }

    var body: some View {
        ZStack {
            MBBackground(showParticles: false)
            ScrollView {
                VStack(spacing: 24) {

                    // ── Header ─────────────────────────────
                    HStack {
                        Button { game.phase = .home } label: {
                            Label("Back", systemImage: "chevron.left")
                                .font(.system(size: 15, weight: .semibold, design: .rounded))
                                .foregroundColor(.white.opacity(0.7))
                        }
                        Spacer()
                        Text("Game Setup")
                            .font(.system(size: 22, weight: .black, design: .rounded))
                            .foregroundColor(.mbYellow)
                        Spacer()
                        Color.clear.frame(width: 60)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 16)

                    // ── Player Names ───────────────────────
                    VStack(alignment: .leading, spacing: 10) {
                        SectionLabel("Players (\(validPlayerCount))")

                        ForEach(game.playerNames.indices, id: \.self) { i in
                            HStack {
                                TextField("Player \(i + 1)", text: $game.playerNames[i])
                                    .focused($focusedField, equals: i)
                                    .font(.system(size: 16, weight: .medium, design: .rounded))
                                    .foregroundColor(.white)
                                    .padding(12)
                                    .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))

                                if game.playerNames.count > 3 {
                                    Button { removePlayer(at: i) } label: {
                                        Image(systemName: "minus.circle.fill")
                                            .foregroundColor(.red.opacity(0.8))
                                            .font(.title3)
                                    }
                                }
                            }
                        }

                        if game.playerNames.count < 10 {
                            Button {
                                game.playerNames.append("")
                                focusedField = game.playerNames.count - 1
                            } label: {
                                Label("Add Player", systemImage: "plus.circle.fill")
                                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                                    .foregroundColor(.mbYellow)
                            }
                            .padding(.top, 4)
                        }
                    }
                    .padding(18)
                    .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 18))
                    .padding(.horizontal, 20)

                    // ── Liars ──────────────────────────────
                    VStack(alignment: .leading, spacing: 12) {
                        SectionLabel("Number of Liars")
                        HStack(spacing: 12) {
                            ForEach(1...4, id: \.self) { n in
                                Button {
                                    game.liarCount = n
                                } label: {
                                    Text("\(n)")
                                        .font(.system(size: 22, weight: .black, design: .rounded))
                                        .frame(width: 52, height: 52)
                                        .background(game.liarCount == n ? Color.mbOrange : Color.white.opacity(0.1),
                                                    in: RoundedRectangle(cornerRadius: 14))
                                        .foregroundColor(.white)
                                }
                            }
                        }
                        Text("Must be less than your player count")
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.3))
                    }
                    .padding(18)
                    .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 18))
                    .padding(.horizontal, 20)

                    // ── Rounds ─────────────────────────────
                    VStack(alignment: .leading, spacing: 12) {
                        SectionLabel("Rounds")
                        HStack(spacing: 12) {
                            ForEach([3, 5, 7, 10], id: \.self) { n in
                                Button { game.totalRounds = n } label: {
                                    Text("\(n)")
                                        .font(.system(size: 22, weight: .black, design: .rounded))
                                        .frame(width: 52, height: 52)
                                        .background(game.totalRounds == n ? Color.mbPurple : Color.white.opacity(0.1),
                                                    in: RoundedRectangle(cornerRadius: 14))
                                        .foregroundColor(.white)
                                }
                            }
                        }
                    }
                    .padding(18)
                    .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 18))
                    .padding(.horizontal, 20)

                    // ── Packs ──────────────────────────────
                    PackSelectorView()
                        .padding(18)
                        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20))
                        .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(.white.opacity(0.08), lineWidth: 1))
                        .padding(.horizontal, 20)

                    // ── Start ──────────────────────────────
                    VStack(spacing: 8) {
                        if !canStart {
                            Text("Need at least 3 players to start")
                                .font(.system(size: 13, weight: .medium, design: .rounded))
                                .foregroundColor(.mbOrange.opacity(0.9))
                        }
                        MBButton(title: "Start Game 🎲", style: .primary) {
                            game.beginGame()
                        }
                        .disabled(!canStart)
                        .opacity(canStart ? 1 : 0.5)
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 32)
                }
            }
        }
        .onAppear {
            game.liarCount = min(game.liarCount, maxLiars)
        }
    }

    private func removePlayer(at index: Int) {
        game.playerNames.remove(at: index)
        game.liarCount = min(game.liarCount, maxLiars)
    }
}
