import SwiftUI

extension Color {
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255)
    }
    static let navy      = Color(hex: 0x061A3A)
    static let deepBlue  = Color(hex: 0x0B2D63)
    static let steelBlue = Color(hex: 0x1F5AB0)
    static let skyMetal  = Color(hex: 0x6FA8F0)
    static let iceBlue   = Color(hex: 0xCFE3FF)
}

enum Chrome {
    static let panel = LinearGradient(
        stops: [.init(color: .navy, location: 0),
                .init(color: .steelBlue, location: 0.35),
                .init(color: .skyMetal, location: 0.5),
                .init(color: .steelBlue, location: 0.65),
                .init(color: .navy, location: 1)],
        startPoint: .topLeading, endPoint: .bottomTrailing)

    static let text = LinearGradient(
        colors: [.iceBlue, .skyMetal, .steelBlue, .skyMetal, .iceBlue],
        startPoint: .top, endPoint: .bottom)

    static let button = LinearGradient(
        colors: [.skyMetal, .steelBlue, .deepBlue],
        startPoint: .top, endPoint: .bottom)

    static let active = LinearGradient(
        colors: [.iceBlue, .skyMetal, .steelBlue],
        startPoint: .top, endPoint: .bottom)

    static let card = LinearGradient(
        colors: [Color.deepBlue.opacity(0.78), Color.navy.opacity(0.93)],
        startPoint: .top, endPoint: .bottom)

    static let dark = LinearGradient(
        colors: [Color.navy.opacity(0.92), Color.navy.opacity(0.92)],
        startPoint: .top, endPoint: .bottom)
}

extension View {
    func panelCard() -> some View {
        self
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 26).fill(Chrome.card))
            .overlay(RoundedRectangle(cornerRadius: 26).stroke(Color.iceBlue.opacity(0.33), lineWidth: 1))
    }
}

struct SectionTitle: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .heavy, design: .rounded))
            .tracking(4)
            .foregroundStyle(Chrome.text)
    }
}

struct MetalButtonStyle: ButtonStyle {
    var active = false
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .heavy, design: .rounded))
            .tracking(1)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .foregroundStyle(active ? Color.navy : Color.iceBlue)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 10).padding(.vertical, 12)
            .background(Capsule().fill(active ? Chrome.active : Chrome.button))
            .overlay(Capsule().stroke(Color.iceBlue.opacity(0.6), lineWidth: 1))
            .shadow(color: Color.black.opacity(0.5), radius: 4, y: 3)
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
    }
}
