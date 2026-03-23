// SplashView.swift
// Memory Bluff – Launch splash screen

import SwiftUI

struct SplashView: View {
    @State private var cardScale: CGFloat = 0.3
    @State private var cardOpacity: CGFloat = 0
    @State private var cardRotation: Double = -25
    @State private var titleOffset: CGFloat = 30
    @State private var titleOpacity: CGFloat = 0
    @State private var taglineOpacity: CGFloat = 0
    @State private var bgFlash: CGFloat = 0
    @State private var done = false
    @State private var showOnboarding = false

    private var isFirstLaunch: Bool {
        !UserDefaults.standard.bool(forKey: "hasLaunched")
    }

    var body: some View {
        ZStack {
            if showOnboarding {
                OnboardingView {
                    UserDefaults.standard.set(true, forKey: "hasLaunched")
                    withAnimation(.easeInOut(duration: 0.4)) {
                        showOnboarding = false
                        done = true
                    }
                }
                .transition(.opacity)
            } else if done {
                RootView()
                    .transition(.opacity)
            } else {
                ZStack {
                    LinearGradient(
                        colors: [Color.mbBgTop, Color.mbBgBottom],
                        startPoint: .top, endPoint: .bottom
                    )
                    .ignoresSafeArea()

                    // Flash overlay
                    Color.white.opacity(bgFlash).ignoresSafeArea()

                    // Ambient glow
                    Circle()
                        .fill(Color.mbPurple.opacity(0.25))
                        .frame(width: 300)
                        .blur(radius: 70)
                        .offset(y: -60)
                        .opacity(cardOpacity)

                    Circle()
                        .fill(Color.mbOrange.opacity(0.15))
                        .frame(width: 250)
                        .blur(radius: 60)
                        .offset(y: 80)
                        .opacity(cardOpacity)

                    VStack(spacing: 20) {
                        Spacer()

                        // ── Card ───────────────────────────
                        Text("🃏")
                            .font(.system(size: 110))
                            .shadow(color: .mbYellow.opacity(0.5), radius: 30)
                            .shadow(color: .mbOrange.opacity(0.3), radius: 50)
                            .scaleEffect(cardScale)
                            .opacity(cardOpacity)
                            .rotationEffect(.degrees(cardRotation))

                        // ── Title ──────────────────────────
                        VStack(spacing: 4) {
                            Text("MEMORY")
                                .font(.system(size: 17, weight: .black, design: .rounded))
                                .foregroundColor(.white.opacity(0.45))
                                .kerning(7)
                            Text("Bluff")
                                .font(.system(size: 62, weight: .black, design: .rounded))
                                .foregroundStyle(LinearGradient(
                                    colors: [.mbYellow, .mbOrange],
                                    startPoint: .leading, endPoint: .trailing
                                ))
                                .shadow(color: .mbYellow.opacity(0.35), radius: 20)
                        }
                        .offset(y: titleOffset)
                        .opacity(titleOpacity)

                        // ── Tagline ────────────────────────
                        Text("Can you spot the liar?")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.45))
                            .opacity(taglineOpacity)

                        Spacer()
                    }
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: showOnboarding)
        .animation(.easeInOut(duration: 0.4), value: done)
        .onAppear { animate() }
    }

    private func animate() {
        // 1 — card slams in
        withAnimation(.spring(response: 0.45, dampingFraction: 0.52).delay(0.1)) {
            cardScale = 1.0
            cardOpacity = 1.0
            cardRotation = 0
        }
        Haptics.impact(.heavy)

        // 2 — brief white flash on impact
        withAnimation(.easeOut(duration: 0.08).delay(0.28)) { bgFlash = 0.15 }
        withAnimation(.easeIn(duration: 0.18).delay(0.36)) { bgFlash = 0 }

        // 3 — title rises up
        withAnimation(.spring(response: 0.5, dampingFraction: 0.65).delay(0.38)) {
            titleOffset = 0
            titleOpacity = 1
        }

        // 4 — tagline fades in
        withAnimation(.easeOut(duration: 0.4).delay(0.62)) {
            taglineOpacity = 1
        }

        // 5 — route to onboarding or home
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
            withAnimation(.easeInOut(duration: 0.5)) {
                if isFirstLaunch { showOnboarding = true }
                else { done = true }
            }
        }
    }
}
