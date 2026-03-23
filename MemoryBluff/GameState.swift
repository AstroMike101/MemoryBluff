import SwiftUI
import Combine


struct Player: Identifiable, Equatable {
    let id = UUID()
    var name: String
    var score: Int = 0
    var isLiar: Bool = false
}

enum GamePhase: Equatable {
    case home
    case setup
    case roleReveal
    case imageView
    case voting
    case results
    case scoreboard
}

class GameState: ObservableObject {
    @Published var playerNames: [String] = ["", "", ""]
    @Published var liarCount: Int = 1
    @Published var drinkingMode: Bool = false
    @Published var totalRounds: Int = 5

    @Published var players: [Player] = []
    @Published var phase: GamePhase = .home
    @Published var currentRound: Int = 1
    @Published var currentImageName: String = ""
    @Published var roleRevealIndex: Int = 0
    @Published var accusedPlayerIndex: Int? = nil

    let imagePool: [String] = (1...8).map { "mb_img\($0)" }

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
        phase = .roleReveal
    }

    private func assignLiars() {
        for i in players.indices { players[i].isLiar = false }
        let count = min(liarCount, players.count - 1)
        var indices = Array(0..<players.count).shuffled()
        for i in 0..<count { players[indices[i]].isLiar = true }
    }

    private func pickImage() {
        currentImageName = imagePool.randomElement() ?? "mb_img1"
    }

    func advanceRoleReveal() {
        let next = roleRevealIndex + 1
        if next < players.count {
            roleRevealIndex = next
        } else {
            phase = .imageView
        }
    }

    func beginVoting() {
        phase = .voting
    }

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

    func nextRound() {
        currentRound += 1
        startRound()
    }

    func endGame() { phase = .scoreboard }

    func resetToHome() {
        players = []
        playerNames = ["", "", ""]
        liarCount = 1
        currentRound = 1
        phase = .home
    }

    var liars: [Player] { players.filter { $0.isLiar } }

    var drinkingVerdict: String {
        guard let accused = accusedPlayerIndex else {
            return "Liar(s) survived — everyone else drinks! 🍺"
        }
        return players[accused].isLiar
            ? "Liar caught — liar(s) drink! 🍺"
            : "Wrong guess — everyone else drinks! 🍺"
    }
}
