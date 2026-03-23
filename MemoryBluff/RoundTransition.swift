//
//  RoundTransition.swift
//  MemoryBluff
//
//  Created by Michael Chen on 3/22/26.
//

// RoundTransitionView.swift
// Memory Bluff – Fullscreen round slam animation

import SwiftUI

struct RoundTransitionView: View {
    @EnvironmentObject var game: GameState
    let onComplete: () -> Void

    @State private var numberScale: CGFloat = 2.5
    @State private var numberOpacity: CGFloat = 0
    @State private var labelOffset: CGFloat = 40
    @State private var labelOpacity: CGFloat = 0
    @State private var bgOpacity: CGFloat = 0
    @State private var glowPulse = false

    var body: some View {
        ZStack {
            // ── Background flash ───────────────────────────
            Color.black.ignoresSafeArea()
                .opacity(bgOpacity)

            LinearGradient(
                colors: [Color.mbPurple.opacity(0.5), Color.mbBgBottom],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()
            .opacity(bgOpacity)

            // ── Glow ring ──────────────────────────────────
            Circle()
                .fill(Color.mbYellow.opacity(0.08))
                .frame(width: glowPulse ? 340 : 200)
                .blur(radius: 40)
                .animation(.easeOut(duration: 0.6), value: glowPulse)

            VStack(spacing: 12) {
                // "ROUND" label
                Text("ROUND")
                    .font(.system(size: 16, weight: .black, design: .rounded))
                    .foregroundColor(.white.opacity(0.5))
                    .kerning(6)
                    .offset(y: labelOffset)
                    .opacity(labelOpacity)

                // Big number slam
                Text("\(game.currentRound)")
                    .font(.system(size: 120, weight: .black, design: .rounded))
                    .foregroundStyle(LinearGradient(
                        colors: [.mbYellow, .mbOrange],
                        startPoint: .top, endPoint: .bottom
                    ))
                    .shadow(color: .mbYellow.opacity(0.5), radius: 30)
                    .scaleEffect(numberScale)
                    .opacity(numberOpacity)

                // Subtitle
                Text(game.currentRound == 1 ? "Let's go!" : game.currentRound == game.totalRounds ? "Final round!" : "Keep it up!")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.white.opacity(0.6))
                    .offset(y: -labelOffset)
                    .opacity(labelOpacity)
            }
        }
        .onAppear { animate() }
    }

    private func animate() {
        // Slam in
        withAnimation(.easeOut(duration: 0.2)) { bgOpacity = 1 }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.55)) {
            numberScale = 1
            numberOpacity = 1
        }
        withAnimation(.spring(response: 0.45, dampingFraction: 0.65).delay(0.1)) {
            labelOffset = 0
            labelOpacity = 1
        }
        glowPulse = true
        Haptics.impact(.heavy)

        // Hold then exit
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) {
            withAnimation(.easeIn(duration: 0.3)) {
                numberOpacity = 0
                labelOpacity = 0
                bgOpacity = 0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                onComplete()
            }
        }
    }
}
