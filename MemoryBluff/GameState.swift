import SwiftUI
import Combine

// MARK: - Settings (persisted)

struct GameSettings {
    var imageDuration: Int {
        didSet { UserDefaults.standard.set(imageDuration, forKey: "imageDuration") }
    }
    var defaultRounds: Int {
        didSet { UserDefaults.standard.set(defaultRounds, forKey: "defaultRounds") }
    }
    var defaultLiars: Int {
        didSet { UserDefaults.standard.set(defaultLiars, forKey: "defaultLiars") }
    }
    var hapticsEnabled: Bool {
        didSet { UserDefaults.standard.set(hapticsEnabled, forKey: "hapticsEnabled") }
    }

    static func load() -> GameSettings {
        let ud = UserDefaults.standard
        return GameSettings(
            imageDuration: ud.object(forKey: "imageDuration") as? Int ?? 6,
            defaultRounds: ud.object(forKey: "defaultRounds") as? Int ?? 5,
            defaultLiars: ud.object(forKey: "defaultLiars") as? Int ?? 1,
            hapticsEnabled: ud.object(forKey: "hapticsEnabled") as? Bool ?? true
        )
    }
}

// MARK: - Player

struct Player: Identifiable, Equatable {
    let id = UUID()
    var name: String
    var score: Int = 0
    var isLiar: Bool = false
}

// MARK: - Phase

enum GamePhase: Equatable {
    case home, setup, roundTransition, roleReveal, imageView, voting, results, scoreboard
}

// MARK: - GameState

class GameState: ObservableObject {
    @Published var settings: GameSettings = GameSettings.load()
    @Published var playerNames: [String] = ["", "", ""]
    @Published var liarCount: Int
    @Published var drinkingMode: Bool = false
    @Published var totalRounds: Int

    @Published var players: [Player] = []
    @Published var phase: GamePhase = .home
    @Published var currentRound: Int = 1
    @Published var currentImageName: String = ""
    @Published var roleRevealIndex: Int = 0
    @Published var accusedPlayerIndex: Int? = nil
    @Published var selectedPackIDs: Set<String> = ["starter"]

    init() {
        let s = GameSettings.load()
        self.settings = s
        self.liarCount = s.defaultLiars
        self.totalRounds = s.defaultRounds
    }

    func beginGame() {
        players = playerNames
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .map { Player(name: $0) }
        currentRound = 1
        startRound()
    }

    func startRound() {
        assignLiars()
        pickImage()
        accusedPlayerIndex = nil
        roleRevealIndex = 0
        phase = .roundTransition
    }

    private func assignLiars() {
        for i in players.indices { players[i].isLiar = false }
        let count = min(liarCount, players.count - 1)
        let indices = Array(0..<players.count).shuffled()
        for i in 0..<count { players[indices[i]].isLiar = true }
    }

    private func pickImage() {
        currentImageName = PackManager.shared.randomImage(from: selectedPackIDs)
    }

    func advanceRoleReveal() {
        let next = roleRevealIndex + 1
        if next < players.count { roleRevealIndex = next } else { phase = .imageView }
    }

    func beginVoting() { phase = .voting }

    func revealResults(accusedIndex: Int?) {
        accusedPlayerIndex = accusedIndex
        applyPoints()
        phase = .results
    }

    private func applyPoints() {
        guard let accused = accusedPlayerIndex else {
            for i in players.indices where players[i].isLiar { players[i].score += 2 }
            return
        }
        if players[accused].isLiar {
            for i in players.indices where !players[i].isLiar { players[i].score += 1 }
        } else {
            for i in players.indices where players[i].isLiar { players[i].score += 2 }
        }
    }

    var isLastRound: Bool { currentRound >= totalRounds }
    func nextRound() { currentRound += 1; startRound() }
    func endGame() { phase = .scoreboard }

    func resetToHome() {
        players = []
        playerNames = ["", "", ""]
        liarCount = settings.defaultLiars
        totalRounds = settings.defaultRounds
        currentRound = 1
        phase = .home
    }

    var liars: [Player] { players.filter { $0.isLiar } }

    var drinkingVerdict: String {
        guard let accused = accusedPlayerIndex else { return "Liar(s) survived — everyone else drinks! 🍺" }
        return players[accused].isLiar ? "Liar caught — liar(s) drink! 🍺" : "Wrong guess — everyone else drinks! 🍺"
    }
}
