// ImageViewPhase.swift
// Memory Bluff – Ready gate → 6-second image countdown

import SwiftUI

struct ImageViewPhase: View {
    @EnvironmentObject var game: GameState
    @State private var isReady = false

    var body: some View {
        if isReady {
            CountdownImageView()
        } else {
            ReadyGateView { withAnimation { isReady = true } }
        }
    }
}

// MARK: - Ready Gate

private struct ReadyGateView: View {
    let onReady: () -> Void

    var body: some View {
        ZStack {
            MBBackground()
            VStack(spacing: 36) {
                Spacer()

                VStack(spacing: 12) {
                    Text("👀")
                        .font(.system(size: 72))
                    Text("Get Ready")
                        .font(.system(size: 38, weight: .black, design: .rounded))
                        .foregroundColor(.mbYellow)
                    Text("The image will appear for\n6 seconds. Memorise everything.")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.65))
                        .multilineTextAlignment(.center)
                }

                Spacer()

                VStack(spacing: 10) {
                    Text("Make sure everyone is watching")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.4))

                    MBButton(title: "Show Image ▶", style: .primary, action: onReady)
                        .padding(.horizontal, 32)
                }

                Spacer().frame(height: 24)
            }
        }
    }
}

// MARK: - Countdown + Image

private struct CountdownImageView: View {
    @EnvironmentObject var game: GameState
    @State private var countdown: Int = 6
    @State private var timerObj: Timer? = nil
    @State private var pulse = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {

                // ── Progress bar ───────────────────────────
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Rectangle().fill(Color.white.opacity(0.15))
                        Rectangle()
                            .fill(timerColor)
                            .frame(width: geo.size.width * (CGFloat(countdown) / 6.0))
                            .animation(.linear(duration: 1), value: countdown)
                    }
                }
                .frame(height: 6)

                // ── Countdown number ───────────────────────
                HStack {
                    Spacer()
                    Text("\(countdown)")
                        .font(.system(size: 36, weight: .black, design: .rounded))
                        .foregroundColor(timerColor)
                        .padding(.trailing, 20)
                        .scaleEffect(pulse ? 1.25 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.5), value: pulse)
                }
                .padding(.vertical, 8)

                Spacer()

                // ── Portrait image ─────────────────────────
                Group {
                    if let uiImage = UIImage(named: game.currentImageName) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: .infinity)
                            .frame(height: UIScreen.main.bounds.height * 0.62)
                            .clipped()
                            .cornerRadius(16)
                            .padding(.horizontal, 16)
                    } else {
                        ZStack {
                            Color.white.opacity(0.05).cornerRadius(16)
                            VStack(spacing: 12) {
                                Image(systemName: "photo")
                                    .font(.system(size: 60))
                                    .foregroundColor(.white.opacity(0.3))
                                Text("Add images to Assets.xcassets\nas mb_img1 … mb_img8")
                                    .font(.system(size: 13, design: .rounded))
                                    .foregroundColor(.white.opacity(0.4))
                                    .multilineTextAlignment(.center)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: UIScreen.main.bounds.height * 0.62)
                        .padding(.horizontal, 16)
                    }
                }

                Spacer()

                Text("Memorise everything!")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(.white.opacity(0.55))
                    .padding(.bottom, 36)
            }
        }
        .onAppear { startTimer() }
        .onDisappear { timerObj?.invalidate() }
    }

    private func startTimer() {
        countdown = 6
        timerObj?.invalidate()
        timerObj = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            pulse = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { pulse = false }
            if countdown > 1 {
                countdown -= 1
            } else {
                timerObj?.invalidate()
                game.beginVoting()
            }
        }
    }

    private var timerColor: Color {
        countdown >= 4 ? .green : countdown >= 2 ? .mbYellow : .mbOrange
    }
}
