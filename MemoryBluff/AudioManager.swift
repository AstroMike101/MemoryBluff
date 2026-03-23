//
//  AudioManager.swift
//  MemoryBluff
//
//  Created by Michael Chen on 3/22/26.
//

// AudioManager.swift
// Memory Bluff – Simple sound effect player

import AVFoundation

class AudioManager {
    static let shared = AudioManager()
    private var players: [String: AVAudioPlayer] = [:]

    private init() { preload() }

    private func preload() {
        ["card_flip", "reveal_sting", "confetti_pop"].forEach { name in
            guard let url = Bundle.main.url(forResource: name, withExtension: "mp3") else { return }
            players[name] = try? AVAudioPlayer(contentsOf: url)
            players[name]?.prepareToPlay()
        }
    }

    func play(_ name: String, volume: Float = 1.0) {
        guard let player = players[name] else { return }
        player.volume = volume
        player.currentTime = 0
        player.play()
    }
}
