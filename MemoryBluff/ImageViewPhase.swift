import SwiftUI

struct ImageViewPhase: View {
    @EnvironmentObject var game: GameState
    @State private var isReady = false

    var body: some View {
        ZStack {
            if isReady {
                CountdownImageView()
                    .transition(.opacity)
            } else {
                ReadyGateView { withAnimation(.easeInOut(duration: 0.4)) { isReady = true } }
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: isReady)
    }
}

// MARK: - Ready Gate
private struct ReadyGateView: View {
    let onReady: () -> Void
    @State private var appeared = false
    @State private var eyePulse = false

    var body: some View {
        ZStack {
            MBBackground()
            VStack(spacing: 0) {
                Spacer()
                VStack(spacing: 24) {
                    ZStack {
                        Circle()
                            .fill(Color.cyan.opacity(0.12))
                            .frame(width: 130, height: 130)
                            .scaleEffect(eyePulse ? 1.15 : 1.0)
                            .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: eyePulse)
                        Text("👀")
                            .font(.system(size: 72))
                            .scaleEffect(appeared ? 1 : 0.4)
                            .opacity(appeared ? 1 : 0)
                            .animation(.spring(response: 0.5, dampingFraction: 0.6).delay(0.1), value: appeared)
                    }

                    VStack(spacing: 10) {
                        Text("Eyes Up")
                            .font(.system(size: 42, weight: .black, design: .rounded))
                            .foregroundStyle(LinearGradient(colors: [.cyan, .mbPurple], startPoint: .leading, endPoint: .trailing))
                            .shadow(color: .cyan.opacity(0.3), radius: 12)
                            .offset(y: appeared ? 0 : 20)
                            .opacity(appeared ? 1 : 0)
                            .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.15), value: appeared)

                        Text("The image appears for 6 seconds.\nEveryone must watch.")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.6))
                            .multilineTextAlignment(.center)
                            .offset(y: appeared ? 0 : 20)
                            .opacity(appeared ? 1 : 0)
                            .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.2), value: appeared)
                    }
                }

                Spacer()

                VStack(spacing: 10) {
                    Text("Make sure everyone is looking")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.3))

                    MBButton(title: "Show the Image", style: .primary, icon: "eye.fill", action: onReady)
                        .padding(.horizontal, 32)
                        .offset(y: appeared ? 0 : 30)
                        .opacity(appeared ? 1 : 0)
                        .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.3), value: appeared)
                }
                Spacer().frame(height: 44)
            }
        }
        .onAppear { appeared = true; eyePulse = true }
    }
}

// MARK: - Countdown + Image
private struct CountdownImageView: View {
    @EnvironmentObject var game: GameState
    @State private var countdown = 0
    @State private var timerObj: Timer?
    @State private var pulse = false
    @State private var imageScale: CGFloat = 1.06
    @State private var imageOpacity: CGFloat = 0

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            // Image
            Group {
                if let uiImage = UIImage(named: game.currentImageName) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity)
                        .frame(height: UIScreen.main.bounds.height * 0.65)
                        .clipped()
                        .scaleEffect(imageScale)
                        .opacity(imageOpacity)
                } else {
                    ZStack {
                        Color.white.opacity(0.04)
                        VStack(spacing: 14) {
                            Image(systemName: "photo.fill")
                                .font(.system(size: 64))
                                .foregroundColor(.white.opacity(0.2))
                            Text("Add mb_img1–mb_img8\nto Assets.xcassets")
                                .font(.system(size: 14, design: .rounded))
                                .foregroundColor(.white.opacity(0.35))
                                .multilineTextAlignment(.center)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: UIScreen.main.bounds.height * 0.65)
                }
            }

            // Top gradient overlay
            VStack {
                LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom)
                    .frame(height: 100)
                Spacer()
                LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom)
                    .frame(height: 120)
            }
            .ignoresSafeArea()

            // UI overlay
            VStack {
                // Progress bar + timer
                VStack(spacing: 0) {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Rectangle().fill(Color.white.opacity(0.1))
                            Rectangle()
                                .fill(LinearGradient(colors: [timerColor, timerColor.opacity(0.6)], startPoint: .leading, endPoint: .trailing))
                                .frame(width: geo.size.width * CGFloat(countdown) / CGFloat(game.settings.imageDuration))
                                .animation(.linear(duration: 1), value: countdown)
                        }
                    }
                    .frame(height: 4)

                    HStack {
                        Text("MEMORISE")
                            .font(.system(size: 11, weight: .black, design: .rounded))
                            .foregroundColor(.white.opacity(0.4))
                            .kerning(2)
                        Spacer()
                        HStack(spacing: 4) {
                            Image(systemName: "timer")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(timerColor)
                            Text("\(countdown)") 
                                .font(.system(size: 22, weight: .black, design: .rounded))
                                .foregroundColor(timerColor)
                                .contentTransition(.numericText())
                                .scaleEffect(pulse ? 1.2 : 1.0)
                                .animation(.spring(response: 0.25, dampingFraction: 0.5), value: pulse)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                }
                .padding(.top, 8)

                Spacer()

                // Bottom hint
                Text("Look closely at every detail")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(.white.opacity(0.5))
                    .padding(.bottom, 36)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) { imageOpacity = 1; imageScale = 1.0 }
            Haptics.notification(.warning)
            startTimer()
        }
        .onDisappear { timerObj?.invalidate() }
    }

    private func startTimer() {
        countdown = game.settings.imageDuration
        timerObj = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if game.settings.hapticsEnabled { Haptics.impact(.light) }
            withAnimation { pulse = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { withAnimation { pulse = false } }
            if countdown > 1 {
                countdown -= 1
            } else {
                timerObj?.invalidate()
                Haptics.notification(.success)
                game.beginVoting()
            }
        }
    }

    private var timerColor: Color {
        countdown >= 4 ? .green : countdown >= 2 ? .mbYellow : .mbOrange
    }
}
