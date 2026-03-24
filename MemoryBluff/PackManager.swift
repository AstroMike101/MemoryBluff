// PackManager.swift
// Memory Bluff – Image pack definitions + unlock state

import SwiftUI
import Combine

// MARK: - Image Pack Model

struct ImagePack: Identifiable {
    let id: String
    let name: String
    let emoji: String
    let description: String
    let images: [String]       // Asset names in xcassets
    let isPremium: Bool
    let previewImage: String   // First image shown as preview

    var isUnlocked: Bool {
        if !isPremium { return true }
        return PackManager.shared.isPremiumUnlocked
    }
}

// MARK: - Pack Manager

class PackManager: ObservableObject {
    static let shared = PackManager()

    // StoreKit product ID — wire this up when ready for App Store
    static let premiumProductID        = "michaelchen.MemoryBluff.premium.lifetime"
    static let premiumMonthlyProductID = "michaelchen.MemoryBluff.premium.monthly"
    static let premiumPrice            = "$9.99"
    static let premiumMonthlyPrice     = "$2.99"

    @Published var isPremiumUnlocked: Bool {
        didSet { UserDefaults.standard.set(isPremiumUnlocked, forKey: "isPremiumUnlocked") }
    }

    // All available packs in display order
    let allPacks: [ImagePack] = [
        ImagePack(
            id: "starter",
            name: "Starter Pack",
            emoji: "🎴",
            description: "The classics. A mix of everyday scenes to get you started.",
            images: (1...8).map { "mb_img\($0)" },
            isPremium: false,
            previewImage: "mb_img1"
        ),
        ImagePack(
            id: "chaos",
            name: "Chaos Scenes",
            emoji: "😂",
            description: "Messy kitchens, crowded beaches, frat parties. Maximum arguments guaranteed.",
            images: (1...8).map { "chaos_\($0)" },
            isPremium: true,
            previewImage: "chaos_1"
        ),
        ImagePack(
            id: "everyday",
            name: "Everyday Life",
            emoji: "🏠",
            description: "Bedrooms, office desks, grocery carts. Relatable scenes everyone can argue about.",
            images: (1...8).map { "everyday_\($0)" },
            isPremium: true,
            previewImage: "everyday_1"
        ),
        ImagePack(
            id: "travel",
            name: "Travel & Places",
            emoji: "🧳",
            description: "Paris cafés, Tokyo alleys, NYC subways. Details hide in every corner.",
            images: (1...8).map { "travel_\($0)" },
            isPremium: true,
            previewImage: "travel_1"
        ),
        ImagePack(
            id: "party",
            name: "Party Pack",
            emoji: "🎉",
            description: "House parties, bars, club scenes. Best played with Drinking Mode on. 🍺",
            images: (1...8).map { "party_\($0)" },
            isPremium: true,
            previewImage: "party_1"
        ),
        ImagePack(
            id: "nostalgia",
            name: "Nostalgia Pack",
            emoji: "🧸",
            description: "Childhood bedrooms, old classrooms, early 2000s setups. Pure memory unlocked.",
            images: (1...8).map { "nostalgia_\($0)" },
            isPremium: true,
            previewImage: "nostalgia_1"
        ),
        ImagePack(
            id: "weird",
            name: "Spot the Weird Thing",
            emoji: "🧠",
            description: "Something is slightly off in every image. False confidence is your enemy.",
            images: (1...8).map { "weird_\($0)" },
            isPremium: true,
            previewImage: "weird_1"
        ),
    ]

    var unlockedPacks: [ImagePack] { allPacks.filter { $0.isUnlocked } }
    var premiumPacks: [ImagePack] { allPacks.filter { $0.isPremium } }

    private init() {
        self.isPremiumUnlocked = UserDefaults.standard.bool(forKey: "isPremiumUnlocked")
    }

    // MARK: - Unlock (call this after successful StoreKit purchase)

    func unlockPremium() {
        isPremiumUnlocked = true
    }

    // MARK: - Dev helper (remove before shipping)

    func resetPremium() {
        isPremiumUnlocked = false
    }

    // MARK: - Pick a random image from selected packs

    func randomImage(from selectedPackIDs: Set<String>) -> String {
        let packs = unlockedPacks.filter { selectedPackIDs.contains($0.id) }
        let images = packs.flatMap { $0.images }
        guard !images.isEmpty else {
            // Fallback to starter pack
            return allPacks[0].images.randomElement() ?? "mb_img1"
        }
        return images.randomElement()!
    }
}
