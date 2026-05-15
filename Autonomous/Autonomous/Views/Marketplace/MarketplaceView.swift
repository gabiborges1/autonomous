import SwiftUI

struct MarketplaceView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                VStack(spacing: 20) {
                    Image(systemName: "storefront")
                        .font(.system(size: 56))
                        .foregroundStyle(.white.opacity(0.2))

                    Text("Marketplace")
                        .font(.title2.bold())
                        .foregroundStyle(.white.opacity(0.6))

                    Text("Em breve: compre peças e carros,\nencontre mecânicos na sua região.")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.4))
                        .multilineTextAlignment(.center)
                }
            }
            .navigationTitle("Mercado")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(Color.appBackground, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}
