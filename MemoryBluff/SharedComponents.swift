import SwiftUI

extension Color {
    static let mbYellow   = Color(red: 1.00, green: 0.85, blue: 0.20)
    static let mbOrange   = Color(red: 1.00, green: 0.48, blue: 0.18)
    static let mbPurple   = Color(red: 0.48, green: 0.25, blue: 0.95)
    static let mbBgTop    = Color(red: 0.07, green: 0.05, blue: 0.18)
    static let mbBgBottom = Color(red: 0.03, green: 0.03, blue: 0.10)
}

struct MBBackground: View {
    var body: some View {
        LinearGradient(colors: [.mbBgTop, .mbBgBottom], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
    }
}

enum MBButtonStyle { case primary, secondary, danger }

struct MBButton: View {
    let title: String
    let style: MBButtonStyle
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 17, weight: .black, design: .rounded))
                .foregroundColor(fgColor)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(bgColor, in: RoundedRectangle(cornerRadius: 16))
        }
    }

    private var bgColor: Color {
        switch style {
        case .primary:   return .mbYellow
        case .secondary: return .white.opacity(0.12)
        case .danger:    return .mbOrange
        }
    }
    private var fgColor: Color {
        switch style {
        case .primary: return Color(red: 0.1, green: 0.07, blue: 0.0)
        default:       return .white
        }
    }
}
