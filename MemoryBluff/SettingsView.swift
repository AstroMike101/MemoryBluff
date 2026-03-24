// SettingsView.swift
// Memory Bluff – App settings (persisted via UserDefaults)

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var game: GameState
    @Environment(\.dismiss) var dismiss
    @ObservedObject var packs = PackManager.shared
    @State private var appeared = false
    @State private var showPaywall = false

    var body: some View {
        ZStack {
            MBBackground()

            VStack(spacing: 0) {
                // ── Header ─────────────────────────────────
                HStack {
                    Text("Settings")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.white.opacity(0.3))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 28)
                .padding(.bottom, 20)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {

                        // ── Premium section ────────────────
                        if !packs.isPremiumUnlocked {
                            SettingsPremiumBanner { showPaywall = true }
                        } else {
                            HStack(spacing: 14) {
                                Text("✨").font(.system(size: 28))
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("Premium Unlocked")
                                        .font(.system(size: 15, weight: .black, design: .rounded))
                                        .foregroundColor(.mbYellow)
                                    Text("All packs and features are yours.")
                                        .font(.system(size: 12, weight: .medium, design: .rounded))
                                        .foregroundColor(.white.opacity(0.5))
                                }
                                Spacer()
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundColor(.mbYellow)
                                    .font(.system(size: 20))
                            }
                            .padding(16)
                            .background(Color.mbYellow.opacity(0.06), in: RoundedRectangle(cornerRadius: 20))
                            .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(Color.mbYellow.opacity(0.2), lineWidth: 1))
                        }

                        // ── Image Timer ────────────────────
                        SettingsCard(
                            icon: "timer",
                            iconColor: .cyan,
                            title: "Image Timer",
                            subtitle: "How long the image is shown each round"
                        ) {
                            VStack(spacing: 10) {
                                HStack {
                                    Text("\(game.settings.imageDuration) seconds")
                                        .font(.system(size: 22, weight: .black, design: .rounded))
                                        .foregroundColor(.mbYellow)
                                    Spacer()
                                }
                                HStack(spacing: 10) {
                                    ForEach([3, 5, 6, 8, 10], id: \.self) { s in
                                        Button {
                                            Haptics.selection()
                                            game.settings.imageDuration = s
                                        } label: {
                                            Text("\(s)s")
                                                .font(.system(size: 14, weight: .black, design: .rounded))
                                                .foregroundColor(.white)
                                                .frame(maxWidth: .infinity)
                                                .padding(.vertical, 10)
                                                .background(
                                                    game.settings.imageDuration == s
                                                        ? Color.cyan.opacity(0.3)
                                                        : Color.white.opacity(0.08),
                                                    in: RoundedRectangle(cornerRadius: 10)
                                                )
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 10)
                                                        .strokeBorder(game.settings.imageDuration == s ? Color.cyan.opacity(0.7) : Color.clear, lineWidth: 1.5)
                                                )
                                        }
                                    }
                                }
                            }
                        }

                        // ── Default Rounds ─────────────────
                        SettingsCard(
                            icon: "repeat",
                            iconColor: .mbPurple,
                            title: "Default Rounds",
                            subtitle: "Pre-selected when starting a new game"
                        ) {
                            HStack(spacing: 10) {
                                ForEach([3, 5, 7, 10], id: \.self) { n in
                                    Button {
                                        Haptics.selection()
                                        game.settings.defaultRounds = n
                                        game.totalRounds = n
                                    } label: {
                                        Text("\(n)")
                                            .font(.system(size: 18, weight: .black, design: .rounded))
                                            .foregroundColor(.white)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 12)
                                            .background(
                                                game.settings.defaultRounds == n
                                                    ? Color.mbPurple.opacity(0.3)
                                                    : Color.white.opacity(0.08),
                                                in: RoundedRectangle(cornerRadius: 12)
                                            )
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .strokeBorder(game.settings.defaultRounds == n ? Color.mbPurple.opacity(0.7) : Color.clear, lineWidth: 1.5)
                                            )
                                    }
                                }
                            }
                        }

                        // ── Default Liars ──────────────────
                        SettingsCard(
                            icon: "theatermasks.fill",
                            iconColor: .mbOrange,
                            title: "Default Liars",
                            subtitle: "Pre-selected liar count for new games"
                        ) {
                            HStack(spacing: 10) {
                                ForEach(1...4, id: \.self) { n in
                                    Button {
                                        Haptics.selection()
                                        game.settings.defaultLiars = n
                                        game.liarCount = n
                                    } label: {
                                        VStack(spacing: 4) {
                                            Text(String(repeating: "😈", count: n))
                                                .font(.system(size: n <= 2 ? 18 : 13))
                                            Text("\(n)")
                                                .font(.system(size: 13, weight: .black, design: .rounded))
                                                .foregroundColor(.white)
                                        }
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                        .background(
                                            game.settings.defaultLiars == n
                                                ? Color.mbOrange.opacity(0.25)
                                                : Color.white.opacity(0.08),
                                            in: RoundedRectangle(cornerRadius: 12)
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .strokeBorder(game.settings.defaultLiars == n ? Color.mbOrange.opacity(0.7) : Color.clear, lineWidth: 1.5)
                                        )
                                    }
                                }
                            }
                        }

                        // ── Toggles ────────────────────────
                        SettingsCard(
                            icon: "gamecontroller.fill",
                            iconColor: .mbYellow,
                            title: "Gameplay",
                            subtitle: "Miscellaneous game options"
                        ) {
                            VStack(spacing: 0) {
                                SettingsToggle(
                                    label: "Haptic Feedback",
                                    icon: "iphone.radiowaves.left.and.right",
                                    isOn: $game.settings.hapticsEnabled
                                )
                                Divider().background(Color.white.opacity(0.08)).padding(.vertical, 4)
                                SettingsToggle(
                                    label: "Drinking Mode",
                                    icon: "drop.fill",
                                    isOn: $game.drinkingMode
                                )
                            }
                        }

                        // ── Dev tools (debug only) ─────────
                        #if DEBUG
                        Button {
                            PackManager.shared.resetPremium()
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "wrench.and.screwdriver")
                                    .font(.system(size: 13, weight: .bold))
                                Text("DEV: Reset Premium")
                                    .font(.system(size: 13, weight: .bold, design: .rounded))
                            }
                            .foregroundColor(.red.opacity(0.6))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Color.red.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
                            .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Color.red.opacity(0.2), lineWidth: 1))
                        }
                        Button {
                            UserDefaults.standard.removeObject(forKey: "hasLaunched")
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "arrow.counterclockwise")
                                    .font(.system(size: 13, weight: .bold))
                                Text("DEV: Reset Onboarding")
                                    .font(.system(size: 13, weight: .bold, design: .rounded))
                            }
                            .foregroundColor(.red.opacity(0.6))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Color.red.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
                            .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Color.red.opacity(0.2), lineWidth: 1))
                        }
                        #endif

                        // ── About ──────────────────────────
                        VStack(spacing: 4) {
                            Text("Memory Bluff")
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                                .foregroundColor(.white.opacity(0.3))
                            Text("v1.0 MVP")
                                .font(.system(size: 12, design: .rounded))
                                .foregroundColor(.white.opacity(0.2))
                        }
                        .padding(.top, 8)
                        .padding(.bottom, 32)
                    }
                    .padding(.horizontal, 20)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 20)
                    .animation(.spring(response: 0.5, dampingFraction: 0.75).delay(0.1), value: appeared)
                }
            }
        }
        .onAppear { appeared = true }
        .sheet(isPresented: $showPaywall) { OnboardingPaywallView(onSkip: { showPaywall = false }, onPurchase: { showPaywall = false }) }
    }
}

// MARK: - Premium Banner (expands to show perks + plan selector)

private struct SettingsPremiumBanner: View {
    let onTap: () -> Void
    @StateObject private var store = StoreKitManager.shared

    let perks: [(String, String)] = [
        ("🎴", "All premium image packs"),
        ("😂", "Chaos Scenes, Travel, Party & more"),
        ("🔮", "Every future pack — automatically"),
        ("🎮", "Upcoming premium game features"),
    ]

    var body: some View {
        VStack(spacing: 14) {
            // Header
            HStack(spacing: 12) {
                Text("✨").font(.system(size: 28))
                VStack(alignment: .leading, spacing: 3) {
                    Text("Upgrade to Premium")
                        .font(.system(size: 16, weight: .black, design: .rounded))
                        .foregroundColor(.mbYellow)
                    Text("Unlock everything, forever.")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.5))
                }
                Spacer()
            }

            // Perks
            VStack(spacing: 8) {
                ForEach(Array(perks.enumerated()), id: \.offset) { _, perk in
                    HStack(spacing: 12) {
                        Text(perk.0).font(.system(size: 18)).frame(width: 28)
                        Text(perk.1)
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundColor(.white.opacity(0.8))
                        Spacer()
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.mbYellow)
                            .font(.system(size: 14))
                    }
                }
            }
            .padding(12)
            .background(.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 14))

            // Price pills
            HStack(spacing: 10) {
                PricePill(
                    title: "Lifetime",
                    price: store.lifetimeDisplayPrice,
                    badge: "BEST VALUE",
                    color: .mbYellow
                )
                PricePill(
                    title: "Monthly",
                    price: "\(store.monthlyDisplayPrice)/mo",
                    badge: nil,
                    color: .mbOrange
                )
            }

            // CTA
            Button(action: onTap) {
                HStack(spacing: 8) {
                    Image(systemName: "lock.open.fill")
                        .font(.system(size: 14, weight: .bold))
                    Text("See Plans")
                        .font(.system(size: 16, weight: .black, design: .rounded))
                }
                .foregroundColor(Color(red: 0.1, green: 0.06, blue: 0.0))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(colors: [.mbYellow, .mbOrange], startPoint: .leading, endPoint: .trailing),
                    in: RoundedRectangle(cornerRadius: 14)
                )
                .shadow(color: .mbYellow.opacity(0.3), radius: 10, y: 4)
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.mbYellow.opacity(0.06))
                .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(Color.mbYellow.opacity(0.25), lineWidth: 1.5))
        )
    }
}

private struct PricePill: View {
    let title: String
    let price: String
    let badge: String?
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            if let badge {
                Text(badge)
                    .font(.system(size: 8, weight: .black, design: .rounded))
                    .foregroundColor(color)
                    .kerning(0.5)
            }
            Text(title)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundColor(.white.opacity(0.6))
            Text(price)
                .font(.system(size: 15, weight: .black, design: .rounded))
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(color.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(color.opacity(0.25), lineWidth: 1))
    }
}

// MARK: - Settings Card Container

private struct SettingsCard<Content: View>: View {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(iconColor.opacity(0.2))
                        .frame(width: 32, height: 32)
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(iconColor)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Text(subtitle)
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.4))
                }
            }
            content()
        }
        .padding(18)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(.white.opacity(0.08), lineWidth: 1))
    }
}

// MARK: - Settings Toggle Row

private struct SettingsToggle: View {
    let label: String
    let icon: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white.opacity(0.5))
                .frame(width: 20)
            Text(label)
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.85))
            Spacer()
            Toggle("", isOn: $isOn)
                .tint(.mbYellow)
                .labelsHidden()
                .onChange(of: isOn) { _ in Haptics.impact(.light) }
        }
        .padding(.vertical, 4)
    }
}
