import SwiftUI

extension Color {
    static let appBackground  = Color(red: 0.051, green: 0.051, blue: 0.051)
    static let appSurface     = Color(red: 0.11,  green: 0.11,  blue: 0.118)
    static let appSurface2    = Color(red: 0.17,  green: 0.17,  blue: 0.18)
    static let healthGreen    = Color(red: 0.204, green: 0.78,  blue: 0.349)
    static let healthYellow   = Color(red: 1.0,   green: 0.624, blue: 0.039)
    static let healthRed      = Color(red: 1.0,   green: 0.231, blue: 0.188)
    static let appPurple      = Color(red: 0.42,  green: 0.31,  blue: 1.0)
}

extension View {
    func cardStyle() -> some View {
        self
            .padding()
            .background(Color.appSurface)
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct OutlinedButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.medium))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color.clear)
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.white.opacity(0.5), lineWidth: 1))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Color.appBackground)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

struct ProgressBarView: View {
    let value: Double
    let color: Color

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.appSurface2)
                RoundedRectangle(cornerRadius: 4)
                    .fill(color)
                    .frame(width: geo.size.width * min(value / 100, 1))
            }
        }
        .frame(height: 8)
    }
}

struct LogoView: View {
    var size: CGFloat = 20

    var body: some View {
        Text("Λ")
            .font(.system(size: size, weight: .bold, design: .serif))
            .foregroundStyle(.white)
            .frame(width: size * 1.8, height: size * 1.8)
            .background(Color.appSurface2)
            .clipShape(Circle())
    }
}
