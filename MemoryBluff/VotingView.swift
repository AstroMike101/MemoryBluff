import SwiftUI

struct VotingView: View {
    @EnvironmentObject var game: GameState
    @State private var selectedIndex: Int? = nil
    @State private var confirmShown = false
    @State private var headerAppeared = false
    @State private var cardsAppeared = false

    var body: some View {
        ZStack {
            MBBackground()

            VStack(spacing: 0) {
                // ── Header ─────────────────────────────────
                VStack(spacing: 8) {
                    RoundPill(current: game.currentRound, total: game.totalRounds)
                        .padding(.top, 28)

                    Text("Who's Bluffing?")
                        .font(.system(size: 32, weight: .black, design: .rounded))
                        .foregroundStyle(LinearGradient(colors: [.mbYellow, .mbOrange], startPoint: .leading, endPoint: .trailing))
                        .shadow(color: .mbYellow.opacity(0.2), radius: 8)
                        .offset(y: headerAppeared ? 0 : 16)
                        .opacity(headerAppeared ? 1 : 0)

                    Text("Discuss, debate, then pick your suspect.")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.5))
                        .offset(y: headerAppeared ? 0 : 10)
                        .opacity(headerAppeared ? 1 : 0)
                }
                .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.05), value: headerAppeared)
                .padding(.bottom, 16)

                // ── Debate reminder ────────────────────────
                HStack(spacing: 12) {
                    Text("🗣️").font(.title2)
                    Text("Go around and say your fact out loud. Then accuse one person as a group.")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.6))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(14)
                .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(.white.opacity(0.1), lineWidth: 1))
                .padding(.horizontal, 20)
                .padding(.bottom, 14)
                .offset(y: headerAppeared ? 0 : 10)
                .opacity(headerAppeared ? 1 : 0)
                .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.12), value: headerAppeared)

                // ── Player grid ────────────────────────────
                ScrollView(showsIndicators: false) {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(game.players.indices, id: \.self) { i in
                            AccuseCard(
                                player: game.players[i],
                                isSelected: selectedIndex == i,
                                delay: Double(i) * 0.05
                            ) {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.65)) {
                                    Haptics.selection()
                                    selectedIndex = selectedIndex == i ? nil : i
                                }
                            }
                            .opacity(cardsAppeared ? 1 : 0)
                            .offset(y: cardsAppeared ? 0 : 20)
                            .animation(.spring(response: 0.45, dampingFraction: 0.7).delay(Double(i) * 0.06), value: cardsAppeared)
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 8)
                }

                // ── Action zone ────────────────────────────
                VStack(spacing: 10) {
                    if let idx = selectedIndex {
                        MBButton(title: "Accuse \(game.players[idx].name)", style: .danger, icon: "hand.point.up.fill") {
                            confirmShown = true
                        }
                        .transition(.scale(scale: 0.85).combined(with: .opacity))
                    } else {
                        Text("Select a suspect above")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.25))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 16))
                    }

                    Button {
                        Haptics.impact(.light)
                        game.revealResults(accusedIndex: nil)
                    } label: {
                        Text("Skip — no accusation")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundColor(.white.opacity(0.3))
                    }
                }
                .animation(.spring(response: 0.35, dampingFraction: 0.7), value: selectedIndex)
                .padding(.horizontal, 24)
                .padding(.bottom, 28)
                .padding(.top, 4)
            }
        }
        .onAppear { headerAppeared = true; DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { cardsAppeared = true } }
        .confirmationDialog(
            selectedIndex != nil ? "Accuse \(game.players[selectedIndex!].name)?" : "",
            isPresented: $confirmShown, titleVisibility: .visible
        ) {
            Button("Lock it in — accuse them", role: .destructive) {
                Haptics.notification(.warning)
                game.revealResults(accusedIndex: selectedIndex)
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Make sure the whole group agrees. This can't be undone.")
        }
    }
}

// MARK: - Accuse Card
private struct AccuseCard: View {
    let player: Player
    let isSelected: Bool
    let delay: Double
    let action: () -> Void

    @State private var shakeOffset: CGFloat = 0
    @State private var bounceScale: CGFloat = 1.0

    private var initials: String {
        player.name.split(separator: " ").prefix(2).compactMap { $0.first.map(String.init) }.joined()
            .ifEmpty(player.name.prefix(2).uppercased())
    }

    var body: some View {
        Button(action: {
            action()
            if !isSelected { triggerSelectAnimation() }
        }) {
            VStack(spacing: 10) {
                ZStack {
                    // Glow ring when selected
                    if isSelected {
                        Circle()
                            .fill(Color.mbOrange.opacity(0.25))
                            .frame(width: 72, height: 72)
                            .blur(radius: 8)
                    }
                    Circle()
                        .fill(isSelected
                              ? LinearGradient(colors: [.mbOrange, .mbPink], startPoint: .topLeading, endPoint: .bottomTrailing)
                              : LinearGradient(colors: [Color.white.opacity(0.1), Color.white.opacity(0.06)], startPoint: .top, endPoint: .bottom))
                        .frame(width: 58, height: 58)
                        .shadow(color: isSelected ? Color.mbOrange.opacity(0.6) : .clear, radius: 14)

                    Text(initials)
                        .font(.system(size: 20, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                }
                .scaleEffect(bounceScale)

                Text(player.name)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .lineLimit(1)

                Group {
                    if isSelected {
                        GlowBadge(text: "SUSPECT", color: .mbOrange)
                    } else {
                        Text(" ").font(.system(size: 10, design: .rounded))
                    }
                }
                .frame(height: 22)
            }
            .padding(.vertical, 18)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(isSelected ? Color.mbOrange.opacity(0.14) : Color.white.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .strokeBorder(isSelected ? Color.mbOrange.opacity(0.7) : Color.white.opacity(0.08),
                                          lineWidth: isSelected ? 2 : 1)
                    )
            )
            .offset(x: shakeOffset)
            .scaleEffect(isSelected ? 1.04 : 1.0)
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.65), value: isSelected)
    }

    private func triggerSelectAnimation() {
        // Bounce the avatar
        withAnimation(.spring(response: 0.2, dampingFraction: 0.4)) { bounceScale = 1.35 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { bounceScale = 1.0 }
        }
        // Shake the card
        let shakes: [CGFloat] = [-10, 9, -6, 5, -3, 0]
        for (i, offset) in shakes.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.06) {
                withAnimation(.spring(response: 0.15, dampingFraction: 0.5)) { shakeOffset = offset }
            }
        }
    }
}

private extension String {
    func ifEmpty(_ fallback: String) -> String { isEmpty ? fallback : self }
}
private extension Substring {
    func uppercased() -> String { String(self).uppercased() }
}
