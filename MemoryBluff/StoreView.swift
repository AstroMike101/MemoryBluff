// StoreView.swift
// Memory Bluff – Premium upgrade sheet

import SwiftUI
import Combine

struct StoreView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var packs = PackManager.shared
    @StateObject private var store = StoreKitManager.shared
    @State private var appeared = false
    @State private var purchasing = false
    @State private var showSuccess = false
    @State private var selectedPlan: PremiumPlan = .lifetime

    enum PremiumPlan { case monthly, lifetime }

    var body: some View {
        ZStack {
            MBBackground()

            if showSuccess {
                PremiumSuccessView { dismiss() }
            } else {
                VStack(spacing: 0) {

                    // ── Header ─────────────────────────────
                    ZStack(alignment: .topTrailing) {
                        VStack(spacing: 10) {
                            Text("✨")
                                .font(.system(size: 52))
                                .shadow(color: .mbYellow.opacity(0.6), radius: 20)
                                .scaleEffect(appeared ? 1 : 0.5)
                                .opacity(appeared ? 1 : 0)
                                .animation(.spring(response: 0.5, dampingFraction: 0.6).delay(0.05), value: appeared)

                            Text("Go Premium")
                                .font(.system(size: 34, weight: .black, design: .rounded))
                                .foregroundStyle(LinearGradient(
                                    colors: [.mbYellow, .mbOrange],
                                    startPoint: .leading, endPoint: .trailing
                                ))

                            Text("Unlock every pack. Forever.")
                                .font(.system(size: 15, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.55))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 36)
                        .padding(.bottom, 20)

                        Button { dismiss() } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 26))
                                .foregroundColor(.white.opacity(0.25))
                        }
                        .padding(.top, 20)
                        .padding(.trailing, 24)
                    }

                    // ── Pack list ──────────────────────────
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 10) {
                            ForEach(Array(packs.premiumPacks.enumerated()), id: \.element.id) { i, pack in
                                PackRow(pack: pack)
                                    .offset(x: appeared ? 0 : 50)
                                    .opacity(appeared ? 1 : 0)
                                    .animation(.spring(response: 0.45, dampingFraction: 0.7).delay(0.1 + Double(i) * 0.06), value: appeared)
                            }

                            // Future packs hint
                            HStack(spacing: 12) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.white.opacity(0.06))
                                        .frame(width: 44, height: 44)
                                    Text("🔮").font(.system(size: 22))
                                }
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("More packs coming soon")
                                        .font(.system(size: 15, weight: .bold, design: .rounded))
                                        .foregroundColor(.white.opacity(0.6))
                                    Text("Premium unlocks everything, forever — including future drops.")
                                        .font(.system(size: 12, weight: .medium, design: .rounded))
                                        .foregroundColor(.white.opacity(0.35))
                                }
                                Spacer()
                            }
                            .padding(14)
                            .background(.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 16))
                            .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(.white.opacity(0.08), lineWidth: 1))
                            .padding(.top, 4)

                            // ── Plan selector ──────────────
                            VStack(spacing: 10) {
                                StorePlanCard(
                                    title: "Lifetime Access",
                                    price: store.lifetimeDisplayPrice,
                                    detail: "One-time payment. Yours forever.",
                                    badge: "BEST VALUE",
                                    badgeColor: .mbYellow,
                                    isSelected: selectedPlan == .lifetime
                                ) { selectedPlan = .lifetime }

                                StorePlanCard(
                                    title: "Monthly",
                                    price: "\(store.monthlyDisplayPrice) / mo",
                                    detail: "Cancel anytime.",
                                    badge: nil,
                                    badgeColor: .clear,
                                    isSelected: selectedPlan == .monthly
                                ) { selectedPlan = .monthly }
                            }
                            .offset(y: appeared ? 0 : 20)
                            .opacity(appeared ? 1 : 0)
                            .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.4), value: appeared)
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 140)
                    }

                    // ── Buy button ─────────────────────────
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
                                     ? "Get Lifetime — \(store.lifetimeDisplayPrice)"
                                     : "Start Monthly — \(store.monthlyDisplayPrice)/mo")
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

                        Button {
                            Task { await handleRestore() }
                        } label: {
                            Text("Restore Purchase")
                                .font(.system(size: 13, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.3))
                        }

                        if let error = store.errorMessage {
                            Text(error)
                                .font(.system(size: 12, design: .rounded))
                                .foregroundColor(.mbOrange)
                                .multilineTextAlignment(.center)
                        }

                        Text("Recurring billing. Cancel anytime in App Store settings.")
                            .font(.system(size: 10, design: .rounded))
                            .foregroundColor(.white.opacity(0.2))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 36)
                    .padding(.top, 12)
                    .background(
                        LinearGradient(colors: [Color.mbBgBottom, Color.mbBgBottom.opacity(0)], startPoint: .bottom, endPoint: .top)
                            .ignoresSafeArea()
                    )
                }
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
            withAnimation { showSuccess = true }
        }
    }

    private func handleRestore() async {
        purchasing = true
        let success = await StoreKitManager.shared.restore()
        purchasing = false
        if success {
            Haptics.notification(.success)
            withAnimation { showSuccess = true }
        }
    }
}

// MARK: - Plan Card

private struct StorePlanCard: View {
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

// MARK: - Pack Row

private struct PackRow: View {
    let pack: ImagePack

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(LinearGradient(
                        colors: [Color.mbPurple.opacity(0.4), Color.mbOrange.opacity(0.3)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ))
                    .frame(width: 48, height: 48)
                Text(pack.emoji).font(.system(size: 24))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(pack.name)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text(pack.description)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.45))
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer()

            Image(systemName: "lock.fill")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.mbOrange.opacity(0.7))
        }
        .padding(14)
        .background(.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(.white.opacity(0.08), lineWidth: 1))
    }
}

// MARK: - Success Screen

private struct PremiumSuccessView: View {
    let onDismiss: () -> Void
    @State private var appeared = false

    var body: some View {
        ZStack {
            MBBackground()
            ConfettiView()
            VStack(spacing: 20) {
                Spacer()
                Text("✨")
                    .font(.system(size: 80))
                    .shadow(color: .mbYellow.opacity(0.6), radius: 30)
                    .scaleEffect(appeared ? 1 : 0.3)
                    .animation(.spring(response: 0.5, dampingFraction: 0.55), value: appeared)

                Text("You're Premium!")
                    .font(.system(size: 36, weight: .black, design: .rounded))
                    .foregroundStyle(LinearGradient(
                        colors: [.mbYellow, .mbOrange],
                        startPoint: .leading, endPoint: .trailing
                    ))

                Text("All packs unlocked. Every future pack too.\nThanks for supporting Memory Bluff 🙏")
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)

                Spacer()

                MBButton(title: "Let's Play!", style: .primary, icon: "play.fill") {
                    onDismiss()
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 48)
            }
        }
        .onAppear { appeared = true }
    }
}
