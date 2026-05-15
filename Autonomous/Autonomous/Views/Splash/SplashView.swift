import SwiftUI

struct SplashView: View {
    @State private var logoOpacity    = 0.0
    @State private var logoScale      = 0.88
    @State private var wordmarkOpacity = 0.0
    @State private var isFinished     = false

    var body: some View {
        if isFinished {
            MainTabView()
                .transition(.opacity)
        } else {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                VStack(spacing: 24) {
                    AutonomousLogoMark(size: 108)
                        .opacity(logoOpacity)
                        .scaleEffect(logoScale)

                    Text("AUTONOMOUS")
                        .font(.system(size: 13, weight: .light))
                        .tracking(10)
                        .foregroundStyle(Color.logoSilver.opacity(0.55))
                        .opacity(wordmarkOpacity)
                }
            }
            .onAppear(perform: runAnimation)
        }
    }

    private func runAnimation() {
        withAnimation(.easeOut(duration: 0.9)) {
            logoOpacity = 1
            logoScale   = 1
        }
        withAnimation(.easeOut(duration: 0.7).delay(0.5)) {
            wordmarkOpacity = 1
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.3) {
            withAnimation(.easeIn(duration: 0.45)) {
                logoOpacity     = 0
                wordmarkOpacity = 0
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.75) {
            withAnimation { isFinished = true }
        }
    }
}
