import SwiftUI

// MARK: - Colors

extension Color {
    static let appBackground  = Color(red: 0.051, green: 0.051, blue: 0.051)
    static let appSurface     = Color(red: 0.11,  green: 0.11,  blue: 0.118)
    static let appSurface2    = Color(red: 0.17,  green: 0.17,  blue: 0.18)
    static let healthGreen    = Color(red: 0.204, green: 0.78,  blue: 0.349)
    static let healthYellow   = Color(red: 1.0,   green: 0.624, blue: 0.039)
    static let healthRed      = Color(red: 1.0,   green: 0.231, blue: 0.188)
    static let appPurple      = Color(red: 0.42,  green: 0.31,  blue: 1.0)
    static let logoSilver     = Color(white: 0.82)
}

// MARK: - Typography

extension Font {
    static let appLargeTitle  = Font.custom("Georgia-Bold",       size: 32)
    static let appTitle       = Font.custom("Georgia-Bold",       size: 24)
    static let appTitle2      = Font.custom("Georgia",            size: 20)
    static let appHeadline    = Font.system(size: 17, weight: .regular, design: .default)
    static let appBody        = Font.system(size: 15, weight: .light,   design: .default)
    static let appCaption     = Font.system(size: 12, weight: .light,   design: .default)
    static let appNumber      = Font.system(size: 48, weight: .thin,    design: .rounded)
    static let appNumberSmall = Font.system(size: 28, weight: .thin,    design: .rounded)
}

// MARK: - View Modifiers

extension View {
    func cardStyle() -> some View {
        self
            .padding()
            .background(Color.appSurface)
            .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Button Styles

struct OutlinedButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.appBody)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color.clear)
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.35), lineWidth: 1))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .light))
            .tracking(1.5)
            .foregroundStyle(Color.appBackground)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 17)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

// MARK: - Components

struct ProgressBarView: View {
    let value: Double
    let color: Color

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.appSurface2)
                RoundedRectangle(cornerRadius: 3)
                    .fill(color)
                    .frame(width: geo.size.width * min(value / 100, 1))
                    .animation(.easeInOut(duration: 0.6), value: value)
            }
        }
        .frame(height: 6)
    }
}

// MARK: - Autonomous Logo Mark

struct AutonomousLogoMark: View {
    var size: CGFloat = 80
    var foregroundColor: Color = .logoSilver
    var backgroundColor: Color = .appBackground

    var body: some View {
        ZStack {
            Text("Λ")
                .font(.custom("Georgia-Bold", size: size))
                .foregroundStyle(foregroundColor)
                .kerning(-size * 0.03)

            // Horizontal cut through the Λ — recreates the gap in the logo
            Rectangle()
                .fill(backgroundColor)
                .frame(width: size * 0.76, height: max(3, size * 0.038))
                .offset(y: size * 0.10)
        }
        .frame(width: size, height: size * 0.92)
        .clipped()
    }
}

// Small circular badge used inline (history, suggestions)
struct LogoView: View {
    var size: CGFloat = 20

    var body: some View {
        AutonomousLogoMark(size: size * 1.1, foregroundColor: .white)
            .frame(width: size * 1.8, height: size * 1.8)
            .background(Color.appSurface2)
            .clipShape(Circle())
    }
}
