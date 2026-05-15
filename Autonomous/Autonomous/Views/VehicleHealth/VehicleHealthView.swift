import SwiftUI

struct VehicleHealthView: View {
    let car: Car

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 16) {
                    Text("Selecione uma opção para agendar")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.6))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)

                    ForEach(car.maintenanceItems.filter { $0.isActive }) { item in
                        MaintenanceItemCard(item: item, car: car)
                    }

                    if car.maintenanceItems.filter({ $0.isActive }).isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "checkmark.seal")
                                .font(.system(size: 48))
                                .foregroundStyle(.white.opacity(0.2))
                            Text("Nenhum item de manutenção ativo.\nAcesse Controle Preventivo para ativar.")
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.5))
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top, 60)
                    }
                }
                .padding(.vertical)
            }
        }
        .navigationTitle("Saúde Preventiva")
        .navigationBarTitleDisplayMode(.large)
        .toolbarBackground(Color.appBackground, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}

private struct MaintenanceItemCard: View {
    let item: MaintenanceItem
    let car: Car

    private var wear: Double { item.wearPercent(currentMileage: car.currentMileage) }
    private var color: Color { item.healthColor(currentMileage: car.currentMileage) }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "wrench.and.screwdriver.fill")
                    .foregroundStyle(.white.opacity(0.7))
                Text(item.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
            }

            Text("\(Int(wear))%")
                .font(.title2.bold())
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .center)

            ProgressBarView(value: wear, color: color)

            HStack(spacing: 16) {
                if let due = item.nextDueDate {
                    Label {
                        Text("Vencimento: \(due.formatted(.dateTime.day().month(.twoDigits).year(.twoDigits)))")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.6))
                    } icon: {
                        Image(systemName: "calendar")
                            .foregroundStyle(.white.opacity(0.4))
                            .font(.caption)
                    }
                }

                Spacer()

                Label {
                    Text("Agendamento pendente")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.6))
                } icon: {
                    Image(systemName: "calendar.badge.clock")
                        .foregroundStyle(.white.opacity(0.4))
                        .font(.caption)
                }
            }

            HStack {
                Text("Materiais")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.5))
                Image(systemName: "wrench.fill")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.5))
                Image(systemName: "gear")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.5))
                Image(systemName: "wind")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.5))
                Image(systemName: "drop.fill")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.5))

                Spacer()

                Button("Comprar") {}
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 6)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.5), lineWidth: 1))
            }
        }
        .cardStyle()
        .padding(.horizontal)
    }
}
