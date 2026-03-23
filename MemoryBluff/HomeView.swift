import SwiftUI

struct HomeView: View {
    @EnvironmentObject var game: GameState
    @State private var showHowToPlay = false
    @State private var showSettings = false
    @State private var titleScale: CGFloat = 0.7
    @State private var titleOpacity: CGFloat = 0
    @State private var buttonsOffset: CGFloat = 40
    @State private var buttonsOpacity: CGFloat = 0
    @State private var cardFloat = false
    @State private var showDrinkConfirm = false

    var body: some View {
        ZStack {
            MBBackground()

            VStack(spacing: 0) {
                Spacer()

                // ── Floating card + title ──────────────────
                VStack(spacing: 20) {
                    ZStack {
                        // Shadow card behind
                        RoundedRectangle(cornerRadius: 28)
                            .fill(Color.mbPurple.opacity(0.3))
                            .frame(width: 110, height: 110)
                            .blur(radius: 20)
                            .offset(y: 8)

                        Text("🃏")
                            .font(.system(size: 88))
                            .shadow(color: .mbYellow.opacity(0.5), radius: 20)
                            .offset(y: cardFloat ? -8 : 0)
                            .animation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true), value: cardFloat)
                    }

                    VStack(spacing: 6) {
                        Text("MEMORY")
                            .font(.system(size: 16, weight: .black, design: .rounded))
                            .foregroundColor(.white.opacity(0.5))
                            .kerning(6)
                        Text("Bluff")
                            .font(.system(size: 58, weight: .black, design: .rounded))
                            .foregroundStyle(LinearGradient(
                                colors: [.mbYellow, .mbOrange],
                                startPoint: .leading, endPoint: .trailing
                            ))
                            .shadow(color: .mbYellow.opacity(0.3), radius: 16)
                    }
                    .scaleEffect(titleScale)
                    .opacity(titleOpacity)
                }

                Spacer()

                // ── Buttons ────────────────────────────────
                VStack(spacing: 12) {
                    MBButton(title: "Start Game", style: .primary, icon: "play.fill") {
                        game.phase = .setup
                    }
                    HStack(spacing: 12) {
                        MBButton(title: "How to Play", style: .secondary, icon: "questionmark.circle") {
                            showHowToPlay = true
                        }
                        MBButton(title: "Settings", style: .secondary, icon: "gearshape.fill") {
                            showSettings = true
                        }
                    }

                    // Drinking mode
                    Button {
                        Haptics.impact(.light)
                        if !game.drinkingMode { showDrinkConfirm = true }
                        else { game.drinkingMode = false }
                    } label: {
                        HStack(spacing: 10) {
                            Text(game.drinkingMode ? "🍺" : "🥤")
                                .font(.system(size: 20))
                                .animation(.bouncy, value: game.drinkingMode)
                            Text(game.drinkingMode ? "Drinking Mode: ON" : "Drinking Mode: OFF")
                                .font(.system(size: 15, weight: .bold, design: .rounded))
                                .foregroundColor(game.drinkingMode ? .mbYellow : .white.opacity(0.5))
                            Spacer()
                            ZStack {
                                Capsule()
                                    .fill(game.drinkingMode ? Color.mbYellow.opacity(0.25) : Color.white.opacity(0.08))
                                    .frame(width: 44, height: 26)
                                Circle()
                                    .fill(game.drinkingMode ? Color.mbYellow : Color.white.opacity(0.3))
                                    .frame(width: 20)
                                    .offset(x: game.drinkingMode ? 9 : -9)
                                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: game.drinkingMode)
                            }
                        }
                        .padding(.horizontal, 18)
                        .padding(.vertical, 14)
                        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .strokeBorder(game.drinkingMode ? Color.mbYellow.opacity(0.4) : Color.clear, lineWidth: 1.5)
                        )
                    }
                }
                .padding(.horizontal, 28)
                .offset(y: buttonsOffset)
                .opacity(buttonsOpacity)

                Spacer().frame(height: 40)
            }
        }
        .onAppear {
            cardFloat = true
            withAnimation(.spring(response: 0.7, dampingFraction: 0.65).delay(0.1)) {
                titleScale = 1; titleOpacity = 1
            }
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.3)) {
                buttonsOffset = 0; buttonsOpacity = 1
            }
        }
        .sheet(isPresented: $showHowToPlay) { HowToPlayView() }
        .sheet(isPresented: $showSettings) { SettingsView() }
        .confirmationDialog("🍺 Drinking Mode", isPresented: $showDrinkConfirm, titleVisibility: .visible) {
            Button("Enable Drinking Mode") { game.drinkingMode = true }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Only enable if all players are of legal drinking age. Drink responsibly.")
        }
    }
}

// MARK: - How To Play
struct HowToPlayView: View {
    @Environment(\.dismiss) var dismiss
    @State private var appeared = false

    let steps: [(String, String, String, Color)] = [
        ("👁️", "Study the Image", "Everyone stares at the same photo for 6 seconds. Memorise every detail.", .cyan),
        ("🤫", "Learn Your Role", "Each player secretly peeks their role card. Liars must bluff convincingly.", .mbPurple),
        ("🗣️", "State Your Fact", "Take turns saying one thing you saw. Liars invent believable facts.", .mbYellow),
        ("🕵️", "Debate & Accuse", "Discuss, argue, call people out. As a group, accuse one person.", .mbOrange),
        ("🏆", "Score Points", "Liar caught → truth-tellers +1 each.\nLiar survives → each liar +2.\nMost points after all rounds wins!", .mbPink)
    ]

    var body: some View {
        ZStack {
            MBBackground()
            VStack(spacing: 0) {
                HStack {
                    Text("How to Play")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.white.opacity(0.3))
                    }
                }
                .padding(24)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        ForEach(Array(steps.enumerated()), id: \.offset) { i, step in
                            HStack(alignment: .top, spacing: 16) {
                                ZStack {
                                    Circle()
                                        .fill(step.3.opacity(0.2))
                                        .frame(width: 48, height: 48)
                                    Text(step.0).font(.system(size: 24))
                                }
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(step.1)
                                        .font(.system(size: 16, weight: .bold, design: .rounded))
                                        .foregroundColor(.white)
                                    Text(step.2)
                                        .font(.system(size: 13, weight: .medium, design: .rounded))
                                        .foregroundColor(.white.opacity(0.6))
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                Spacer()
                            }
                            .padding(16)
                            .background(step.3.opacity(0.08), in: RoundedRectangle(cornerRadius: 18))
                            .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(step.3.opacity(0.2), lineWidth: 1))
                            .offset(x: appeared ? 0 : 60)
                            .opacity(appeared ? 1 : 0)
                            .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(Double(i) * 0.07), value: appeared)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
            }
        }
        .onAppear { appeared = true }
    }
}
