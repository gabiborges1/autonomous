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
    @State private var showLogService = false

    var body: some View {
        HStack {
            Toggle(isOn: Binding(
                get: { item.isActive },
                set: { newValue in
                    if newValue {
                        showLogService = true
                    } else {
                        item.isActive = false
                        try? context.save()
                    }
                }
            )) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.name)
                        .font(.subheadline)
                        .foregroundStyle(.white)

                    if item.isActive, let date = item.lastDoneDate {
                        Text("Último: \(date.formatted(.dateTime.day().month().year()))")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.4))
                    }
                }
            }
            .tint(Color.healthGreen)

            Button(action: {}) {
                Image(systemName: "info.circle")
                    .foregroundStyle(.white.opacity(0.4))
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 14)
        .sheet(isPresented: $showLogService) {
            LogPastServiceView(item: item, car: car, onCancel: {
                item.isActive = false
            })
        }
    }
}

private struct LogPastServiceView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let item: MaintenanceItem
    let car: Car
    let onCancel: () -> Void

    @State private var lastDate = Date()
    @State private var lastKm = ""
    @State private var neverDone = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                VStack(alignment: .leading, spacing: 24) {
                    Text("Quando foi a última vez que você fez\n\(item.name.lowercased())?")
                        .font(.title3.bold())
                        .foregroundStyle(.white)
                        .lineSpacing(4)
                        .padding(.top, 8)

                    Toggle(isOn: $neverDone) {
                        Text("Nunca fiz este serviço")
                            .font(.subheadline)
                            .foregroundStyle(.white)
                    }
                    .tint(Color.healthGreen)

                    if !neverDone {
                        VStack(alignment: .leading, spacing: 16) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Data")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.5))

                                DatePicker("", selection: $lastDate, in: ...Date(), displayedComponents: .date)
                                    .datePickerStyle(.compact)
                                    .labelsHidden()
                                    .colorScheme(.dark)
                                    .padding()
                                    .background(Color.appSurface)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Quilometragem")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.5))

                                TextField("", text: $lastKm,
                                          prompt: Text("Ex: 90000").foregroundStyle(.white.opacity(0.3)))
                                    .keyboardType(.numberPad)
                                    .foregroundStyle(.white)
                                    .padding()
                                    .background(Color.appSurface)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        }
                    }

                    Spacer()

                    Button("Confirmar") {
                        saveAndActivate()
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.bottom, 8)
                }
                .padding(24)
            }
            .navigationTitle("Último serviço")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar") {
                        onCancel()
                        dismiss()
                    }
                    .foregroundStyle(.white)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func saveAndActivate() {
        item.isActive = true

        if neverDone {
            item.lastDoneDate = nil
            item.lastDoneKm = nil
        } else {
            item.lastDoneDate = lastDate
            item.lastDoneKm = Double(lastKm)

            let record = MaintenanceRecord(
                itemName: item.name,
                date: lastDate,
                mileage: Double(lastKm) ?? car.currentMileage,
                isSystemEvent: false
            )
            record.car = car
            car.records.append(record)
        }

        try? context.save()
        dismiss()
    }
}
