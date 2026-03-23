import SwiftUI

struct HomeView: View {
    @EnvironmentObject var game: GameState
    @State private var showHowToPlay = false

    var body: some View {
        ZStack {
            MBBackground()
            VStack(spacing: 32) {
                Spacer()
                VStack(spacing: 6) {
                    Text("🃏").font(.system(size: 64))
                    Text("Memory Bluff")
                        .font(.system(size: 42, weight: .black, design: .rounded))
                        .foregroundStyle(LinearGradient(colors: [.mbYellow, .mbOrange], startPoint: .leading, endPoint: .trailing))
                    Text("The party game of truth & lies")
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                }
                Spacer()
                VStack(spacing: 14) {
                    MBButton(title: "Start Game", style: .primary) { game.phase = .setup }
                    MBButton(title: "How to Play", style: .secondary) { showHowToPlay = true }
                }
                .padding(.horizontal, 32)
                HStack {
                    Label("Drinking Mode", systemImage: "drop.fill")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(.white.opacity(0.85))
                    Spacer()
                    Toggle("", isOn: $game.drinkingMode).tint(.mbOrange).labelsHidden()
                }
                .padding(.horizontal, 36)
                .padding(.vertical, 14)
                .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal, 32)
                Spacer().frame(height: 20)
            }
        }
        .sheet(isPresented: $showHowToPlay) { HowToPlayView() }
    }
}

struct HowToPlayView: View {
    @Environment(\.dismiss) var dismiss
    let steps: [(String, String, String)] = [
        ("👁️", "Study the Image", "Everyone stares at the same photo for 6 seconds. Memorise everything."),
        ("🤫", "Learn Your Role", "Each player secretly peeks their role card. Liars must bluff; truth-tellers tell the truth."),
        ("🗣️", "Discuss", "Go around the group. Each player says one thing they saw. Debate, argue, call people out."),
        ("👆", "Accuse", "As a group, agree on one person to accuse of lying."),
        ("🏆", "Score", "Liar caught = truth-tellers +1 each.\nLiar survives = each liar +2.\nMost points wins!")
    ]
    var body: some View {
        ZStack {
            MBBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("How to Play")
                        .font(.system(size: 30, weight: .black, design: .rounded))
                        .foregroundColor(.mbYellow)
                        .padding(.top, 8)
                    ForEach(Array(steps.enumerated()), id: \.offset) { _, step in
                        HStack(alignment: .top, spacing: 14) {
                            Text(step.0).font(.title)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(step.1).font(.system(size: 17, weight: .bold, design: .rounded)).foregroundColor(.white)
                                Text(step.2).font(.system(size: 14, design: .rounded)).foregroundColor(.white.opacity(0.75)).fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .padding(14)
                        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
                    }
                    MBButton(title: "Got it!", style: .primary) { dismiss() }.padding(.top, 8)
                }
                .padding(24)
            }
        }
    }
}
