import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 2

    var body: some View {
        TabView(selection: $selectedTab) {
            PreventiveControlView()
                .tabItem { Label("Controle", systemImage: "slider.horizontal.3") }
                .tag(0)

            AppointmentsView()
                .tabItem { Label("Agendamentos", systemImage: "calendar") }
                .tag(1)

            HomeView()
                .tabItem { Label("Início", systemImage: "car.fill") }
                .tag(2)

            MarketplaceView()
                .tabItem { Label("Mercado", systemImage: "storefront") }
                .tag(3)

            HistoryView()
                .tabItem { Label("Histórico", systemImage: "clock.arrow.circlepath") }
                .tag(4)
        }
        .tint(.white)
        #if os(iOS)
        .toolbarBackground(Color.appSurface, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        #endif
    }
}
