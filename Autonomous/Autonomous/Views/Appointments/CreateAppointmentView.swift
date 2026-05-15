import SwiftUI
import SwiftData

struct CreateAppointmentView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let car: Car

    @State private var selectedItem: MaintenanceItem?
    @State private var scheduledDate = Date()
    @State private var notes = ""

    var activeItems: [MaintenanceItem] {
        car.maintenanceItems.filter { $0.isActive }
    }

    var canSchedule: Bool { selectedItem != nil }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 28) {

                        // Item picker
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Serviço")
                                .font(.appCaption)
                                .foregroundStyle(.white.opacity(0.5))
                                .tracking(1)
                                .textCase(.uppercase)

                            if activeItems.isEmpty {
                                Text("Nenhum item ativo no Controle Preventivo.\nAcesse a aba Controle para ativar serviços.")
                                    .font(.appBody)
                                    .foregroundStyle(.white.opacity(0.4))
                                    .padding()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(Color.appSurface)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            } else {
                                VStack(spacing: 0) {
                                    ForEach(activeItems) { item in
                                        Button(action: { selectedItem = item }) {
                                            HStack {
                                                Image(systemName: selectedItem?.id == item.id
                                                      ? "checkmark.circle.fill" : "circle")
                                                    .foregroundStyle(selectedItem?.id == item.id
                                                                     ? Color.healthGreen : .white.opacity(0.3))
                                                Text(item.name)
                                                    .font(.appBody)
                                                    .foregroundStyle(.white)
                                                Spacer()
                                                let wear = item.wearPercent(currentMileage: car.currentMileage)
                                                Text("\(Int(wear))%")
                                                    .font(.appCaption)
                                                    .foregroundStyle(item.healthColor(currentMileage: car.currentMileage))
                                            }
                                            .padding(.horizontal)
                                            .padding(.vertical, 14)
                                        }
                                        if item.id != activeItems.last?.id {
                                            Divider().background(Color.appSurface2)
                                        }
                                    }
                                }
                                .background(Color.appSurface)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }

                        // Date picker
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Data")
                                .font(.appCaption)
                                .foregroundStyle(.white.opacity(0.5))
                                .tracking(1)
                                .textCase(.uppercase)

                            DatePicker("", selection: $scheduledDate, in: Date()..., displayedComponents: .date)
                                .datePickerStyle(.graphical)
                                .labelsHidden()
                                .colorScheme(.dark)
                                .padding()
                                .background(Color.appSurface)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .tint(Color.healthGreen)
                        }

                        // Notes
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Observações")
                                .font(.appCaption)
                                .foregroundStyle(.white.opacity(0.5))
                                .tracking(1)
                                .textCase(.uppercase)

                            TextEditor(text: $notes)
                                .frame(minHeight: 80)
                                .padding(12)
                                .background(Color.appSurface)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .foregroundStyle(.white)
                                .scrollContentBackground(.hidden)
                                .overlay(alignment: .topLeading) {
                                    if notes.isEmpty {
                                        Text("Opcional — mecânico, endereço, lembrete…")
                                            .font(.appBody)
                                            .foregroundStyle(.white.opacity(0.25))
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 20)
                                            .allowsHitTesting(false)
                                    }
                                }
                        }

                        Button("Agendar") { save() }
                            .buttonStyle(PrimaryButtonStyle())
                            .disabled(!canSchedule)
                            .opacity(canSchedule ? 1 : 0.4)
                            .padding(.bottom, 8)
                    }
                    .padding(24)
                }
            }
            .navigationTitle("Novo agendamento")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar") { dismiss() }
                        .foregroundStyle(.white)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func save() {
        guard let item = selectedItem else { return }
        let appointment = Appointment(
            itemName: item.name,
            scheduledDate: scheduledDate,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        appointment.car = car
        car.appointments.append(appointment)
        try? context.save()
        dismiss()
    }
}
