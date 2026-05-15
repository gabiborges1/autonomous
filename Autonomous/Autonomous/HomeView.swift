import SwiftUI
import SwiftData

struct HomeView: View {
    @Query private var cars: [Car]
    @AppStorage("userName") private var userName = "Usuário"
    @State private var showAddVehicle = false
    @State private var showVehicleHealth = false
    @State private var showUpdateMileage = false
    @State private var showAddSymptom = false

    var currentCar: Car? { cars.first }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        carSection
                        actionButtons

                        if let car = currentCar {
                            healthCard(car: car)
                            mileageCard(car: car)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 24)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Text("Olá, \(userName)!")
                        .font(.title.bold())
                        .foregroundStyle(.white)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: 16) {
                        Button(action: {}) {
                            Image(systemName: "bell.fill")
                                .foregroundStyle(.white)
                                .overlay(alignment: .topTrailing) {
                                    Circle()
                                        .fill(.red)
                                        .frame(width: 8, height: 8)
                                        .offset(x: 3, y: -3)
                                }
                        }
                        Button(action: {}) {
                            Image(systemName: "line.3.horizontal")
                                .foregroundStyle(.white)
                        }
                    }
                }
            }
            .sheet(isPresented: $showAddVehicle) {
                AddVehicleView()
            }
            .sheet(isPresented: $showUpdateMileage) {
                if let car = currentCar {
                    UpdateMileageView(car: car)
                }
            }
            .sheet(isPresented: $showAddSymptom) {
                if let car = currentCar {
                    AddSymptomView(car: car)
                }
            }
            .navigationDestination(isPresented: $showVehicleHealth) {
                if let car = currentCar {
                    VehicleHealthView(car: car)
                }
            }
        }
    }

    // MARK: - Subviews

    @ViewBuilder
    var carSection: some View {
        if let car = currentCar {
            VStack(spacing: 6) {
                CarImageView(brand: car.brand, model: car.model)
                    .frame(height: 180)
                    .padding(.top, 8)

                Text(car.displayName)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.5))
            }
        } else {
            VStack(spacing: 16) {
                Image(systemName: "car.side")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 120)
                    .foregroundStyle(.white.opacity(0.2))
                    .padding(.top, 24)

                Text("Nenhum veículo cadastrado")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.4))
            }
        }
    }

    var actionButtons: some View {
        HStack(spacing: 12) {
            Button("Adicionar veículo") {
                showAddVehicle = true
            }
            .buttonStyle(OutlinedButtonStyle())

            Button("Adicionar sintoma") { showAddSymptom = true }
                .buttonStyle(OutlinedButtonStyle())
        }
    }

    func healthCard(car: Car) -> some View {
        Button(action: { showVehicleHealth = true }) {
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "wrench.and.screwdriver.fill")
                        .foregroundStyle(.white.opacity(0.7))
                    Text("Saúde do veículo")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.white)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.5))
                }

                Text("\(Int(car.overallHealthPercent))%")
                    .font(.title.bold())
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .center)

                ProgressBarView(value: car.overallHealthPercent, color: car.healthColor)
            }
            .cardStyle()
        }
        .buttonStyle(.plain)
    }

    func mileageCard(car: Car) -> some View {
        Button(action: { showUpdateMileage = true }) {
            HStack {
                Spacer()
                Text(mileageFormatted(car.currentMileage))
                    .font(.title.bold())
                    .foregroundStyle(.white)
                + Text(" km")
                    .font(.title.bold())
                    .foregroundStyle(.white.opacity(0.6))
                Spacer()
            }
            .overlay(alignment: .trailing) {
                Image(systemName: "pencil")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.3))
                    .padding(.trailing, 16)
            }
            .cardStyle()
        }
        .buttonStyle(.plain)
    }

    private func mileageFormatted(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = "."
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "\(Int(value))"
    }
}
