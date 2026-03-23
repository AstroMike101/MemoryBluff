// PackSelectorView.swift
// Memory Bluff – Pack picker shown on the setup screen

import SwiftUI

struct PackSelectorView: View {
    @EnvironmentObject var game: GameState
    @ObservedObject var packs = PackManager.shared
    @State private var showStore = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel("Image Packs")

            VStack(spacing: 8) {
                ForEach(packs.allPacks) { pack in
                    PackToggleRow(
                        pack: pack,
                        isSelected: game.selectedPackIDs.contains(pack.id),
                        onTap: {
                            if pack.isUnlocked {
                                Haptics.selection()
                                togglePack(pack)
                            } else {
                                Haptics.impact(.light)
                                showStore = true
                            }
                        }
                    )
                }
            }

            if !packs.isPremiumUnlocked {
                Button { showStore = true } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "lock.open.fill")
                            .font(.system(size: 13, weight: .bold))
                        Text("Unlock all packs — \(PackManager.premiumPrice) lifetime")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                    }
                    .foregroundColor(.mbYellow)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.mbYellow.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Color.mbYellow.opacity(0.3), lineWidth: 1))
                }
                .padding(.top, 2)
            }
        }
        .sheet(isPresented: $showStore) { StoreView() }
    }

    private func togglePack(_ pack: ImagePack) {
        if game.selectedPackIDs.contains(pack.id) {
            if game.selectedPackIDs.count > 1 {
                game.selectedPackIDs.remove(pack.id)
            }
        } else {
            game.selectedPackIDs.insert(pack.id)
        }
    }
}

// MARK: - Pack Toggle Row

private struct PackToggleRow: View {
    let pack: ImagePack
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // Emoji icon
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(isSelected && pack.isUnlocked
                              ? LinearGradient(colors: [.mbPurple.opacity(0.4), .mbOrange.opacity(0.3)], startPoint: .topLeading, endPoint: .bottomTrailing)
                              : LinearGradient(colors: [.white.opacity(0.07), .white.opacity(0.04)], startPoint: .top, endPoint: .bottom))
                        .frame(width: 40, height: 40)
                    Text(pack.emoji).font(.system(size: 20))
                }

                // Name + description
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(pack.name)
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(pack.isUnlocked ? .white : .white.opacity(0.4))
                        if !pack.isUnlocked {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.mbOrange.opacity(0.7))
                        }
                        if !pack.isPremium {
                            Text("FREE")
                                .font(.system(size: 9, weight: .black, design: .rounded))
                                .foregroundColor(.mbYellow)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 2)
                                .background(Color.mbYellow.opacity(0.15), in: Capsule())
                        }
                    }
                    Text(pack.description)
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.35))
                        .lineLimit(1)
                }

                Spacer()

                // Checkmark or premium badge
                if pack.isUnlocked {
                    ZStack {
                        Circle()
                            .fill(isSelected ? Color.mbYellow : Color.white.opacity(0.08))
                            .frame(width: 24, height: 24)
                        if isSelected {
                            Image(systemName: "checkmark")
                                .font(.system(size: 11, weight: .black))
                                .foregroundColor(Color(red: 0.1, green: 0.06, blue: 0.0))
                        }
                    }
                } else {
                    Text("PREMIUM")
                        .font(.system(size: 9, weight: .black, design: .rounded))
                        .foregroundColor(.mbOrange)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 4)
                        .background(Color.mbOrange.opacity(0.12), in: Capsule())
                        .overlay(Capsule().strokeBorder(Color.mbOrange.opacity(0.3), lineWidth: 1))
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(isSelected && pack.isUnlocked ? Color.mbYellow.opacity(0.07) : Color.white.opacity(0.04))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .strokeBorder(isSelected && pack.isUnlocked ? Color.mbYellow.opacity(0.4) : Color.white.opacity(0.07), lineWidth: 1)
                    )
            )
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}
