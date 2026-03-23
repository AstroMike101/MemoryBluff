import SwiftUI

struct SetupView: View {
    @EnvironmentObject var game: GameState
    @FocusState private var focusedField: Int?
    private var validCount: Int { game.playerNames.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }.count }
    private var maxLiars: Int { max(1, validCount - 1) }
    private var canStart: Bool { validCount >= 3 }

    var body: some View {
        ZStack {
            MBBackground()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 22) {
                    HStack {
                        Button { game.phase = .home } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "chevron.left").font(.system(size: 14, weight: .bold))
                                Text("Back").font(.system(size: 15, weight: .semibold, design: .rounded))
                            }.foregroundColor(.white.opacity(0.5))
                        }
                        Spacer()
                        Text("Setup").font(.system(size: 22, weight: .black, design: .rounded)).foregroundColor(.white)
                        Spacer()
                        Color.clear.frame(width: 60)
                    }
                    .padding(.horizontal, 24).padding(.top, 20)

                    // Players
                    VStack(alignment: .leading, spacing: 12) {
                        SectionLabel("Players (\(validCount) / 10)")
                        ForEach(game.playerNames.indices, id: \.self) { i in
                            HStack(spacing: 10) {
                                ZStack {
                                    Circle().fill(Color.mbPurple.opacity(0.3)).frame(width: 34, height: 34)
                                    Text(String(i + 1)).font(.system(size: 14, weight: .black, design: .rounded)).foregroundColor(.white.opacity(0.7))
                                }
                                TextField("Player \(i + 1)", text: $game.playerNames[i])
                                    .focused($focusedField, equals: i)
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 14).padding(.vertical, 12)
                                    .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(focusedField == i ? Color.mbYellow.opacity(0.5) : Color.clear, lineWidth: 1.5))
                                if game.playerNames.count > 3 {
                                    Button { game.playerNames.remove(at: i); game.liarCount = min(game.liarCount, maxLiars) } label: {
                                        Image(systemName: "xmark.circle.fill").foregroundColor(.white.opacity(0.25)).font(.title3)
                                    }
                                }
                            }
                        }
                        if game.playerNames.count < 10 {
                            Button { game.playerNames.append(""); DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { focusedField = game.playerNames.count - 1 } } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: "plus.circle.fill")
                                    Text("Add Player")
                                }
                                .font(.system(size: 15, weight: .semibold, design: .rounded))
                                .foregroundColor(.mbYellow).padding(.top, 4)
                            }
                        }
                    }
                    .padding(18).background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20))
                    .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(.white.opacity(0.08), lineWidth: 1))
                    .padding(.horizontal, 20)

                    // Liars
                    VStack(alignment: .leading, spacing: 12) {
                        SectionLabel("Liars per round")
                        HStack(spacing: 10) {
                            ForEach(1...min(maxLiars, 4), id: \.self) { n in
                                Button { Haptics.selection(); game.liarCount = n } label: {
                                    VStack(spacing: 4) {
                                        Text(String(repeating: "😈", count: n)).font(.system(size: n == 1 ? 24 : n == 2 ? 18 : 14))
                                        Text("\(n)").font(.system(size: 13, weight: .black, design: .rounded)).foregroundColor(.white)
                                    }
                                    .frame(maxWidth: .infinity).padding(.vertical, 12)
                                    .background(game.liarCount == n ? Color.mbOrange.opacity(0.25) : Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 14))
                                    .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(game.liarCount == n ? Color.mbOrange.opacity(0.7) : Color.clear, lineWidth: 1.5))
                                }
                            }
                        }
                    }
                    .padding(18).background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20))
                    .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(.white.opacity(0.08), lineWidth: 1))
                    .padding(.horizontal, 20)

                    // Rounds
                    VStack(alignment: .leading, spacing: 12) {
                        SectionLabel("Number of rounds")
                        HStack(spacing: 10) {
                            ForEach([3, 5, 7, 10], id: \.self) { n in
                                Button { Haptics.selection(); game.totalRounds = n } label: {
                                    Text("\(n)").font(.system(size: 22, weight: .black, design: .rounded))
                                        .frame(maxWidth: .infinity).padding(.vertical, 14)
                                        .background(game.totalRounds == n ? Color.mbPurple.opacity(0.3) : Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 14))
                                        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(game.totalRounds == n ? Color.mbPurple.opacity(0.7) : Color.clear, lineWidth: 1.5))
                                        .foregroundColor(.white)
                                }
                            }
                        }
                    }
                    .padding(18).background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20))
                    .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(.white.opacity(0.08), lineWidth: 1))
                    .padding(.horizontal, 20)

                    VStack(spacing: 8) {
                        if !canStart { Text("Need at least 3 players").font(.system(size: 13, design: .rounded)).foregroundColor(.mbOrange.opacity(0.8)) }
                        MBButton(title: "Let's Play", style: .primary, icon: "play.fill") { game.beginGame() }
                            .disabled(!canStart).opacity(canStart ? 1 : 0.45)
                    }
                    .padding(.horizontal, 24).padding(.bottom, 36)
                }
            }
        }
    }
}
