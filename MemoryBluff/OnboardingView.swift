// OnboardingView.swift
// Memory Bluff – First launch onboarding + paywall

import SwiftUI

// MARK: - Onboarding Slide Model

struct OnboardingSlide {
    let emoji: String
    let title: String
    let subtitle: String
    let accentColor: Color
}

// MARK: - Main Onboarding View

struct OnboardingView: View {
    let onComplete: () -> Void

    @State private var currentPage = 0
    @State private var dragOffset: CGFloat = 0
    @State private var showPaywall = false

    let slides: [OnboardingSlide] = [
        OnboardingSlide(
            emoji: "👁️",
            title: "Study the Image",
            subtitle: "Everyone stares at the same photo for a few seconds.\nMemorise every single detail.",
            accentColor: .cyan
        ),
        OnboardingSlide(
            emoji: "🤫",
            title: "Learn Your Role",
            subtitle: "Pass the phone around. Each player secretly peeks their role card.\nAre you a liar or a truth teller?",
            accentColor: .mbPurple
        ),
        OnboardingSlide(
            emoji: "🗣️",
            title: "State Your Fact",
            subtitle: "Take turns saying one thing you saw in the image.\nLiars must sound convincing.",
            accentColor: .mbYellow
        ),
        OnboardingSlide(
            emoji: "🕵️",
            title: "Debate & Accuse",
            subtitle: "Argue, call people out, and agree on one suspect.\nIs your gut right?",
            accentColor: .mbOrange
        ),
        OnboardingSlide(
            emoji: "🏆",
            title: "Score Points",
            subtitle: "Liar caught → truth tellers each get +1.\nLiar survives → each liar gets +2.\nMost points after all rounds wins!",
            accentColor: .mbYellow
        ),
    ]

    var isLastSlide: Bool { currentPage == slides.count - 1 }

    var body: some View {
        ZStack {
            MBBackground()

            if showPaywall {
                OnboardingPaywallView(onSkip: onComplete, onPurchase: onComplete)
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            } else {
                VStack(spacing: 0) {
                    // ── Skip button ────────────────────────
                    HStack {
                        Spacer()
                        Button {
                            withAnimation(.easeInOut(duration: 0.35)) {
                                showPaywall = true
                            }
                        } label: {
                            Text("Skip")
                                .font(.system(size: 15, weight: .semibold, design: .rounded))
                                .foregroundColor(.white.opacity(0.35))
                                .padding(.horizontal, 20)
                                .padding(.vertical, 10)
                        }
                    }
                    .padding(.top, 12)
                    .padding(.horizontal, 8)

                    // ── Slide pager ────────────────────────
                    TabView(selection: $currentPage) {
                        ForEach(slides.indices, id: \.self) { i in
                            SlideView(slide: slides[i])
                                .tag(i)
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    .animation(.spring(response: 0.5, dampingFraction: 0.8), value: currentPage)

                    // ── Dot indicators ─────────────────────
                    HStack(spacing: 8) {
                        ForEach(slides.indices, id: \.self) { i in
                            Capsule()
                                .fill(i == currentPage ? slides[currentPage].accentColor : Color.white.opacity(0.2))
                                .frame(width: i == currentPage ? 22 : 7, height: 7)
                                .animation(.spring(response: 0.4, dampingFraction: 0.7), value: currentPage)
                        }
                    }
                    .padding(.bottom, 28)

                    // ── Next / See Plans button ────────────
                    VStack(spacing: 12) {
                        MBButton(
                            title: isLastSlide ? "See Plans 🚀" : "Next",
                            style: .primary,
                            icon: isLastSlide ? nil : "arrow.right"
                        ) {
                            if isLastSlide {
                                withAnimation(.easeInOut(duration: 0.35)) {
                                    showPaywall = true
                                }
                            } else {
                                withAnimation { currentPage += 1 }
                            }
                        }

                        if isLastSlide {
                            Button {
                                withAnimation(.easeInOut(duration: 0.35)) {
                                    showPaywall = true
                                }
                            } label: {
                                Text("Skip for now")
                                    .font(.system(size: 13, weight: .medium, design: .rounded))
                                    .foregroundColor(.white.opacity(0.3))
                            }
                        }
                    }
                    .padding(.horizontal, 32)
                    .padding(.bottom, 44)
                }
            }
        }
        .animation(.easeInOut(duration: 0.35), value: showPaywall)
    }
}

// MARK: - Individual Slide

private struct SlideView: View {
    let slide: OnboardingSlide
    @State private var appeared = false

    var body: some View {
        VStack(spacing: 28) {
            Spacer()

            // Emoji with glow
            ZStack {
                Circle()
                    .fill(slide.accentColor.opacity(0.15))
                    .frame(width: 150, height: 150)
                    .blur(radius: 30)
                Text(slide.emoji)
                    .font(.system(size: 90))
                    .shadow(color: slide.accentColor.opacity(0.5), radius: 20)
                    .scaleEffect(appeared ? 1 : 0.5)
                    .opacity(appeared ? 1 : 0)
                    .animation(.spring(response: 0.5, dampingFraction: 0.6).delay(0.05), value: appeared)
            }

            VStack(spacing: 14) {
                Text(slide.title)
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .offset(y: appeared ? 0 : 20)
                    .opacity(appeared ? 1 : 0)
                    .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.1), value: appeared)

                Text(slide.subtitle)
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 32)
                    .offset(y: appeared ? 0 : 20)
                    .opacity(appeared ? 1 : 0)
                    .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.15), value: appeared)
            }

            Spacer()
            Spacer()
        }
        .onAppear {
            appeared = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { appeared = true }
        }
        .onDisappear { appeared = false }
    }
}

// MARK: - Paywall Slide

struct OnboardingPaywallView: View {
    let onSkip: () -> Void
    let onPurchase: () -> Void

    @State private var appeared = false
    @State private var selectedPlan: PremiumPlan = .lifetime
    @State private var purchasing = false

    enum PremiumPlan { case monthly, lifetime }

    let perks: [(String, String)] = [
        ("🎴", "All premium image packs"),
        ("😂", "Chaos Scenes, Travel, Party & more"),
        ("🔮", "Every future pack — automatically"),
        ("🎮", "Upcoming premium game features"),
        ("⚡️", "Support indie development"),
    ]

    var body: some View {
        ZStack {
            MBBackground()

            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // ── Header ─────────────────────────
                        VStack(spacing: 10) {
                            Text("✨")
                                .font(.system(size: 64))
                                .shadow(color: .mbYellow.opacity(0.6), radius: 20)
                                .scaleEffect(appeared ? 1 : 0.4)
                                .animation(.spring(response: 0.5, dampingFraction: 0.6).delay(0.05), value: appeared)
                                .padding(.top, 32)

                            Text("Go Premium")
                                .font(.system(size: 36, weight: .black, design: .rounded))
                                .foregroundStyle(LinearGradient(
                                    colors: [.mbYellow, .mbOrange],
                                    startPoint: .leading, endPoint: .trailing
                                ))

                            Text("Unlock the full Memory Bluff experience.")
                                .font(.system(size: 15, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.55))
                                .multilineTextAlignment(.center)
                        }
                        .offset(y: appeared ? 0 : 20)
                        .opacity(appeared ? 1 : 0)
                        .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.1), value: appeared)

                        // ── Perks ──────────────────────────
                        VStack(spacing: 10) {
                            ForEach(Array(perks.enumerated()), id: \.offset) { i, perk in
                                HStack(spacing: 14) {
                                    Text(perk.0)
                                        .font(.system(size: 22))
                                        .frame(width: 36)
                                    Text(perk.1)
                                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                                        .foregroundColor(.white.opacity(0.85))
                                    Spacer()
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.mbYellow)
                                        .font(.system(size: 16))
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14))
                                .offset(x: appeared ? 0 : 40)
                                .opacity(appeared ? 1 : 0)
                                .animation(.spring(response: 0.45, dampingFraction: 0.7).delay(0.15 + Double(i) * 0.06), value: appeared)
                            }
                        }
                        .padding(.horizontal, 24)

                        // ── Plan selector ──────────────────
                        VStack(spacing: 10) {
                            PlanCard(
                                title: "Lifetime Access",
                                price: "$9.99",
                                detail: "One-time payment. Yours forever.",
                                badge: "BEST VALUE",
                                badgeColor: .mbYellow,
                                isSelected: selectedPlan == .lifetime
                            ) { selectedPlan = .lifetime }

                            PlanCard(
                                title: "Monthly",
                                price: "$2.99 / mo",
                                detail: "Cancel anytime.",
                                badge: nil,
                                badgeColor: .clear,
                                isSelected: selectedPlan == .monthly
                            ) { selectedPlan = .monthly }
                        }
                        .padding(.horizontal, 24)
                        .offset(y: appeared ? 0 : 20)
                        .opacity(appeared ? 1 : 0)
                        .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.4), value: appeared)

                        Spacer().frame(height: 100)
                    }
                }

                // ── Bottom CTA ─────────────────────────
                VStack(spacing: 10) {
                    Button {
                        Task { await handlePurchase() }
                    } label: {
                        HStack(spacing: 10) {
                            if purchasing {
                                ProgressView().tint(.black).scaleEffect(0.85)
                            } else {
                                Image(systemName: "lock.open.fill")
                                    .font(.system(size: 15, weight: .bold))
                            }
                            Text(purchasing ? "Processing…" : selectedPlan == .lifetime
                             ? "Get Lifetime — \(StoreKitManager.shared.lifetimeDisplayPrice)"
                             : "Start Monthly — \(StoreKitManager.shared.monthlyDisplayPrice)/mo")
                                .font(.system(size: 17, weight: .black, design: .rounded))
                        }
                        .foregroundColor(Color(red: 0.1, green: 0.06, blue: 0.0))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 17)
                        .background(
                            LinearGradient(colors: [.mbYellow, .mbOrange], startPoint: .leading, endPoint: .trailing),
                            in: RoundedRectangle(cornerRadius: 18)
                        )
                        .shadow(color: .mbYellow.opacity(0.4), radius: 16, y: 6)
                    }
                    .disabled(purchasing)

                    Button { onSkip() } label: {
                        Text("No thanks, continue for free")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.3))
                    }

                    Text("Recurring billing. Cancel anytime in App Store settings.")
                        .font(.system(size: 10, design: .rounded))
                        .foregroundColor(.white.opacity(0.2))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
                .padding(.top, 12)
                .background(
                    LinearGradient(colors: [Color.mbBgBottom, Color.mbBgBottom.opacity(0)], startPoint: .bottom, endPoint: .top)
                        .ignoresSafeArea()
                )
            }
        }
        .onAppear { appeared = true }
    }

    private func handlePurchase() async {
        purchasing = true
        let productID = selectedPlan == .lifetime
            ? PackManager.premiumProductID
            : PackManager.premiumMonthlyProductID
        let success = await StoreKitManager.shared.purchase(productID)
        purchasing = false
        if success {
            Haptics.notification(.success)
            onPurchase()
        }
    }
}

// MARK: - Plan Card

private struct PlanCard: View {
    let title: String
    let price: String
    let detail: String
    let badge: String?
    let badgeColor: Color
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: { Haptics.selection(); onTap() }) {
            HStack(spacing: 16) {
                // Radio circle
                ZStack {
                    Circle()
                        .strokeBorder(isSelected ? Color.mbYellow : Color.white.opacity(0.2), lineWidth: 2)
                        .frame(width: 22, height: 22)
                    if isSelected {
                        Circle()
                            .fill(Color.mbYellow)
                            .frame(width: 12, height: 12)
                    }
                }

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 8) {
                        Text(title)
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        if let badge {
                            Text(badge)
                                .font(.system(size: 9, weight: .black, design: .rounded))
                                .foregroundColor(badgeColor)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(badgeColor.opacity(0.15), in: Capsule())
                                .overlay(Capsule().strokeBorder(badgeColor.opacity(0.4), lineWidth: 1))
                        }
                    }
                    Text(detail)
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.4))
                }

                Spacer()

                Text(price)
                    .font(.system(size: 16, weight: .black, design: .rounded))
                    .foregroundColor(isSelected ? .mbYellow : .white.opacity(0.6))
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? Color.mbYellow.opacity(0.08) : Color.white.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(isSelected ? Color.mbYellow.opacity(0.5) : Color.white.opacity(0.1), lineWidth: isSelected ? 1.5 : 1)
                    )
            )
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}
