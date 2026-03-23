import SwiftUI

struct RoleRevealView: View {
    @EnvironmentObject var game: GameState
    @State private var revealed = false
    @State private var flipped = false
    @State private var nameScale: CGFloat = 0.8
    @State private var nameOpacity: CGFloat = 0
    @State private var shakeOffset: CGFloat = 0

    private var player: Player { game.players[game.roleRevealIndex] }
    private var isLast: Bool { game.roleRevealIndex == game.players.count - 1 }
    private var progress: Int { game.roleRevealIndex + 1 }

    var body: some View {
        ZStack {
            MBBackground()

            VStack(spacing: 0) {
                // ── Top bar ────────────────────────────────
                VStack(spacing: 10) {
                    RoundPill(current: progress, total: game.players.count)
                        .padding(.top, 24)
                    Text("Round \(game.currentRound) of \(game.totalRounds)")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(.white.opacity(0.35))
                        .kerning(1)
                        .textCase(.uppercase)
                }

                Spacer()

                // ── Name ───────────────────────────────────
                VStack(spacing: 6) {
                    Text("Pass to")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.5))
                    Text(player.name)
                        .font(.system(size: 40, weight: .black, design: .rounded))
                        .foregroundColor(.mbYellow)
                        .shadow(color: .mbYellow.opacity(0.4), radius: 12)
                        .scaleEffect(nameScale)
                        .opacity(nameOpacity)
                }

                Spacer().frame(height: 32)

                // ── Flip card ─────────────────────────────
                ZStack {
                    // Back face
                    CardBackFace()
                        .opacity(flipped ? 0 : 1)
                        .rotation3DEffect(.degrees(flipped ? 180 : 0), axis: (0, 1, 0))

                    // Front face
                    RoleCardFace(isLiar: player.isLiar)
                        .opacity(flipped ? 1 : 0)
                        .rotation3DEffect(.degrees(flipped ? 0 : -180), axis: (0, 1, 0))
                }
                .frame(width: 270, height: 370)
                .offset(x: shakeOffset)
                .onTapGesture {
                    guard !revealed else { return }
                    Haptics.impact(.heavy)
                    AudioManager.shared.play("card_flip")
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                        flipped = true
                        revealed = true
                    }
                    if player.isLiar { triggerShake() }
                }

                if !revealed {
                    Text("Tap to reveal — cover from others")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.35))
                        .padding(.top, 16)
                }

                Spacer()

                // ── Continue ───────────────────────────────
                if revealed {
                    VStack(spacing: 8) {
                        MBButton(
                            title: isLast ? "Everyone's ready — show image" : "Got it · Pass the phone",
                            style: .primary,
                            icon: isLast ? "eye.fill" : "arrow.right"
                        ) {
                            Haptics.impact(.medium)
                            revealed = false
                            flipped = false
                            game.advanceRoleReveal()
                            animateName()
                        }
                        if !isLast {
                            Text("\(game.players.count - progress) player\(game.players.count - progress == 1 ? "" : "s") remaining")
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.3))
                        }
                    }
                    .padding(.horizontal, 32)
                    .padding(.bottom, 32)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                } else {
                    Spacer().frame(height: 100)
                }
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: revealed)
        .onAppear { animateName() }
    }

    private func animateName() {
        nameScale = 0.75; nameOpacity = 0
        withAnimation(.spring(response: 0.5, dampingFraction: 0.65).delay(0.1)) {
            nameScale = 1; nameOpacity = 1
        }
    }

    private func triggerShake() {
        withAnimation(.default) { shakeOffset = -10 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            withAnimation(.default) { shakeOffset = 10 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                withAnimation(.default) { shakeOffset = -6 }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                    withAnimation(.spring()) { shakeOffset = 0 }
                }
            }
        }
    }
}

// MARK: - Card Back
private struct CardBackFace: View {
    @State private var shine = false
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28)
                .fill(LinearGradient(
                    colors: [Color(red: 0.28, green: 0.14, blue: 0.65), Color(red: 0.15, green: 0.07, blue: 0.38)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ))
                .shadow(color: Color.mbPurple.opacity(0.5), radius: 24, y: 10)

            // Grid pattern
            Canvas { ctx, size in
                let spacing: CGFloat = 22
                var path = Path()
                var x: CGFloat = 0
                while x < size.width {
                    path.move(to: CGPoint(x: x, y: 0))
                    path.addLine(to: CGPoint(x: x, y: size.height))
                    x += spacing
                }
                var y: CGFloat = 0
                while y < size.height {
                    path.move(to: CGPoint(x: 0, y: y))
                    path.addLine(to: CGPoint(x: size.width, y: y))
                    y += spacing
                }
                ctx.stroke(path, with: .color(.white.opacity(0.06)), lineWidth: 1)
            }
            .clipShape(RoundedRectangle(cornerRadius: 28))

            VStack(spacing: 14) {
                Text("🃏").font(.system(size: 80))
                    .shadow(color: .white.opacity(0.2), radius: 10)
                Text("TAP TO REVEAL")
                    .font(.system(size: 14, weight: .black, design: .rounded))
                    .foregroundColor(.white.opacity(0.8))
                    .kerning(2)
                Text("Keep it secret!")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.35))
            }
        }
    }
}

// MARK: - Role Card Face
private struct RoleCardFace: View {
    let isLiar: Bool
    @State private var pulse = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28)
                .fill(LinearGradient(
                    colors: isLiar
                        ? [Color(red: 0.9, green: 0.25, blue: 0.1), Color(red: 0.6, green: 0.08, blue: 0.25)]
                        : [Color(red: 0.08, green: 0.65, blue: 0.38), Color(red: 0.04, green: 0.42, blue: 0.28)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ))
                .shadow(color: (isLiar ? Color.mbOrange : Color.green).opacity(0.6), radius: 28, y: 10)

            // Glow ring
            RoundedRectangle(cornerRadius: 28)
                .strokeBorder((isLiar ? Color.mbOrange : Color.green).opacity(pulse ? 0.6 : 0.2), lineWidth: 2)
                .scaleEffect(pulse ? 1.02 : 1.0)
                .animation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true), value: pulse)

            VStack(spacing: 18) {
                Text(isLiar ? "😈" : "😇")
                    .font(.system(size: 88))
                    .shadow(color: .white.opacity(0.2), radius: 8)

                VStack(spacing: 8) {
                    Text(isLiar ? "YOU'RE A" : "TRUTH")
                        .font(.system(size: 13, weight: .black, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                        .kerning(3)
                    Text(isLiar ? "LIAR" : "TELLER")
                        .font(.system(size: 44, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        .shadow(color: .white.opacity(0.3), radius: 8)
                }

                Text(isLiar
                     ? "Invent a convincing fact.\nDon't get caught."
                     : "Tell the truth.\nHelp catch the liar.")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
        }
        .onAppear { pulse = true }
    }
}
