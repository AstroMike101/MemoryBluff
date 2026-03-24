import SwiftUI

// MARK: - Brand Colors
extension Color {
    static let mbYellow   = Color(red: 1.00, green: 0.85, blue: 0.20)
    static let mbOrange   = Color(red: 1.00, green: 0.48, blue: 0.18)
    static let mbPurple   = Color(red: 0.48, green: 0.25, blue: 0.95)
    static let mbPink     = Color(red: 0.95, green: 0.25, blue: 0.60)
    static let mbBgTop    = Color(red: 0.07, green: 0.05, blue: 0.18)
    static let mbBgBottom = Color(red: 0.03, green: 0.02, blue: 0.12)
}

// MARK: - Haptics
struct Haptics {
    static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }
    static func notification(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        UINotificationFeedbackGenerator().notificationOccurred(type)
    }
    static func selection() {
        UISelectionFeedbackGenerator().selectionChanged()
    }
}

// MARK: - Animated Background
struct MBBackground: View {
    var showParticles: Bool = true
    @State private var animate = false
    @State private var sparks: [Spark] = []

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.mbBgTop, .mbBgBottom],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color.mbPurple.opacity(0.18))
                .frame(width: 320).blur(radius: 60)
                .offset(x: animate ? 40 : -40, y: animate ? -60 : -80)
                .animation(.easeInOut(duration: 7).repeatForever(autoreverses: true), value: animate)

            Circle()
                .fill(Color.mbOrange.opacity(0.12))
                .frame(width: 260).blur(radius: 60)
                .offset(x: animate ? -60 : 60, y: animate ? 200 : 280)
                .animation(.easeInOut(duration: 9).repeatForever(autoreverses: true), value: animate)

            if showParticles {
                ForEach(sparks) { spark in
                    Circle()
                        .fill(spark.color)
                        .frame(width: spark.size, height: spark.size)
                        .position(spark.position)
                        .opacity(spark.opacity)
                }
            }
        }
        .ignoresSafeArea()
        .onAppear { animate = true; if showParticles { spawnSparks() } }
    }

    private func spawnSparks() {
        let colors: [Color] = [
            .mbYellow.opacity(0.7),
            .mbPurple.opacity(0.6),
            .white.opacity(0.5),
            .mbOrange.opacity(0.4)
        ]
        let w = UIScreen.main.bounds.width
        let h = UIScreen.main.bounds.height

        DispatchQueue.global(qos: .background).async {
            let newSparks = (0..<14).map { _ in
                Spark(
                    color: colors.randomElement()!,
                    size: CGFloat.random(in: 1.5...3.0),
                    position: CGPoint(x: .random(in: 0...w), y: .random(in: 0...h)),
                    opacity: Double.random(in: 0.3...0.7)
                )
            }
            DispatchQueue.main.async {
                self.sparks = newSparks
                withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                    for i in self.sparks.indices {
                        self.sparks[i].opacity = Double.random(in: 0.03...0.12)
                    }
                }
            }
        }
    }
}

struct Spark: Identifiable {
    let id = UUID()
    var color: Color
    var size: CGFloat
    var position: CGPoint
    var opacity: Double
}

// MARK: - Button
enum MBButtonStyle { case primary, secondary, danger, ghost }

struct MBButton: View {
    let title: String
    let style: MBButtonStyle
    var icon: String? = nil
    let action: () -> Void
    @State private var pressed = false

    var body: some View {
        Button {
            Haptics.impact(style == .danger ? .heavy : .medium)
            action()
        } label: {
            HStack(spacing: 8) {
                if let icon { Image(systemName: icon).font(.system(size: 15, weight: .bold)) }
                Text(title).font(.system(size: 17, weight: .black, design: .rounded))
            }
            .foregroundColor(fgColor)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(bgGradient, in: RoundedRectangle(cornerRadius: 18))
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .strokeBorder(borderColor, lineWidth: style == .ghost ? 1.5 : 0)
            )
            .shadow(color: shadowColor.opacity(0.4), radius: pressed ? 4 : 12, y: pressed ? 2 : 6)
            .scaleEffect(pressed ? 0.96 : 1.0)
        }
        .buttonStyle(PressButtonStyle(pressed: $pressed))
    }

    private var bgGradient: LinearGradient {
        switch style {
        case .primary:
            return LinearGradient(colors: [.mbYellow, Color(red: 1.0, green: 0.7, blue: 0.1)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .secondary:
            return LinearGradient(colors: [.white.opacity(0.13), .white.opacity(0.07)], startPoint: .top, endPoint: .bottom)
        case .danger:
            return LinearGradient(colors: [.mbOrange, .mbPink], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .ghost:
            return LinearGradient(colors: [.clear, .clear], startPoint: .top, endPoint: .bottom)
        }
    }
    private var fgColor: Color {
        switch style {
        case .primary: return Color(red: 0.1, green: 0.06, blue: 0.0)
        default: return .white
        }
    }
    private var borderColor: Color { style == .ghost ? .white.opacity(0.25) : .clear }
    private var shadowColor: Color {
        switch style {
        case .primary: return .mbYellow
        case .danger:  return .mbOrange
        default:       return .clear
        }
    }
}

struct PressButtonStyle: ButtonStyle {
    @Binding var pressed: Bool
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .onChange(of: configuration.isPressed) { pressed = $0 }
    }
}

// MARK: - Glowing Badge
struct GlowBadge: View {
    let text: String
    let color: Color
    @State private var pulse = false

    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .black, design: .rounded))
            .foregroundColor(color)
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .background(color.opacity(0.15), in: Capsule())
            .overlay(Capsule().strokeBorder(color.opacity(0.4), lineWidth: 1))
            .shadow(color: color.opacity(pulse ? 0.6 : 0.2), radius: pulse ? 8 : 4)
            .onAppear { withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) { pulse = true } }
    }
}

// MARK: - Confetti
struct ConfettiView: View {
    @State private var particles: [ConfettiParticle] = []

    var body: some View {
        ZStack {
            ForEach(particles) { p in
                RoundedRectangle(cornerRadius: 2)
                    .fill(p.color)
                    .frame(width: p.size, height: p.size * 0.5)
                    .position(p.position)
                    .rotationEffect(.degrees(p.rotation))
                    .opacity(p.opacity)
            }
        }
        .ignoresSafeArea()
        .onAppear { burst() }
    }

    private func burst() {
        let colors: [Color] = [.mbYellow, .mbOrange, .mbPurple, .mbPink, .green, .cyan]
        particles = (0..<60).map { _ in
            ConfettiParticle(
                color: colors.randomElement()!,
                size: CGFloat.random(in: 6...14),
                position: CGPoint(x: CGFloat.random(in: 0...UIScreen.main.bounds.width), y: -20),
                rotation: Double.random(in: 0...360),
                opacity: 1
            )
        }
        withAnimation(.easeIn(duration: 2.2)) {
            for i in particles.indices {
                particles[i].position.y = CGFloat.random(in: 400...900)
                particles[i].position.x += CGFloat.random(in: -80...80)
                particles[i].rotation += Double.random(in: 180...720)
                particles[i].opacity = 0
            }
        }
    }
}

struct ConfettiParticle: Identifiable {
    let id = UUID()
    var color: Color
    var size: CGFloat
    var position: CGPoint
    var rotation: Double
    var opacity: Double
}

// MARK: - Section Label
struct SectionLabel: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .black, design: .rounded))
            .foregroundColor(.white.opacity(0.4))
            .kerning(1.5)
            .textCase(.uppercase)
    }
}

// MARK: - Round Pill
struct RoundPill: View {
    let current: Int
    let total: Int
    var body: some View {
        HStack(spacing: 5) {
            ForEach(0..<total, id: \.self) { i in
                Capsule()
                    .fill(i < current ? Color.mbYellow : Color.white.opacity(0.15))
                    .frame(width: i < current ? 18 : 6, height: 6)
                    .animation(.spring(response: 0.4, dampingFraction: 0.7), value: current)
            }
        }
    }
}
