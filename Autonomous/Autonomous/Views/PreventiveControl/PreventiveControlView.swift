import SwiftUI
import SwiftData

struct PreventiveControlView: View {
    @Query private var cars: [Car]
    @Environment(\.modelContext) private var context

    var currentCar: Car? { cars.first }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                if let car = currentCar {
                    itemList(car: car)
                } else {
                    emptyState
                }

                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button(action: {}) {
                            Image(systemName: "plus")
                                .font(.title2.weight(.semibold))
                                .foregroundStyle(Color.appBackground)
                                .frame(width: 56, height: 56)
                                .background(Color.white)
                                .clipShape(Circle())
                                .shadow(radius: 4)
                        }
                        .padding(.trailing, 24)
                        .padding(.bottom, 16)
                    }
                }
            }
            .navigationTitle("Controle Preventivo")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(Color.appBackground, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    func itemList(car: Car) -> some View {
        ScrollView {
            VStack(spacing: 0) {
                autonomousSuggestionBanner
                    .padding(.horizontal)
                    .padding(.top, 8)
                    .padding(.bottom, 8)

                Divider().background(Color.appSurface2)

                ForEach(car.maintenanceItems) { item in
                    MaintenanceToggleRow(item: item, car: car)
                    Divider().background(Color.appSurface2)
                }
            }
        }
    }

    var autonomousSuggestionBanner: some View {
        HStack(spacing: 10) {
            LogoView(size: 14)
            Text("Sugestão Autonomous")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))
            Spacer()
        }
        .padding(.vertical, 8)
    }

    var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "car.side")
                .font(.system(size: 48))
                .foregroundStyle(.white.opacity(0.2))
            Text("Cadastre um veículo para ativar o controle preventivo.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.5))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
}

private struct MaintenanceToggleRow: View {
    let item: MaintenanceItem
    let car: Car
    @Environment(\.modelContext) private var context

    var body: some View {
        HStack {
            Toggle(isOn: Binding(
                get: { item.isActive },
                set: { newValue in
                    item.isActive = newValue
                    try? context.save()
                }
            )) {
                Text(item.name)
                    .font(.subheadline)
                    .foregroundStyle(.white)
            }
            .tint(Color.healthGreen)

            Button(action: {}) {
                Image(systemName: "info.circle")
                    .foregroundStyle(.white.opacity(0.4))
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 14)
    }
}
