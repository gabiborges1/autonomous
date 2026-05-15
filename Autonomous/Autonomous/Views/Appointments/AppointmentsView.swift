import SwiftUI
import SwiftData

struct AppointmentsView: View {
    @Query private var cars: [Car]
    @Environment(\.modelContext) private var context
    @State private var showCreate = false

    var car: Car? { cars.first }

    var pending: [Appointment] {
        (car?.appointments ?? [])
            .filter { $0.isPending }
            .sorted { $0.scheduledDate < $1.scheduledDate }
    }

    var past: [Appointment] {
        (car?.appointments ?? [])
            .filter { !$0.isPending }
            .sorted { $0.scheduledDate > $1.scheduledDate }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                Group {
                    if pending.isEmpty && past.isEmpty {
                        emptyState
                    } else {
                        appointmentList
                    }
                }

                // FAB
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button(action: { showCreate = true }) {
                            Image(systemName: "plus")
                                .font(.title2.weight(.semibold))
                                .foregroundStyle(Color.appBackground)
                                .frame(width: 56, height: 56)
                                .background(Color.white)
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.3), radius: 6, y: 3)
                        }
                        .padding(.trailing, 24)
                        .padding(.bottom, 16)
                    }
                }
            }
            .navigationTitle("Agendamentos")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(Color.appBackground, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .sheet(isPresented: $showCreate) {
                if let car { CreateAppointmentView(car: car) }
            }
        }
    }

    // MARK: - Empty state

    var emptyState: some View {
        VStack(spacing: 20) {
            ZStack {
                Image(systemName: "car.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(.white.opacity(0.1))
                Image(systemName: "clock.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(.white.opacity(0.1))
                    .offset(x: 26, y: -20)
            }
            Text("Nenhum agendamento ainda.\nToque em + para criar um.")
                .font(.appBody)
                .foregroundStyle(.white.opacity(0.4))
                .multilineTextAlignment(.center)
        }
    }

    // MARK: - List

    var appointmentList: some View {
        List {
            if !pending.isEmpty {
                Section {
                    ForEach(pending) { apt in
                        AppointmentRow(appointment: apt)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    cancel(apt)
                                } label: {
                                    Label("Cancelar", systemImage: "xmark.circle")
                                }
                            }
                            .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                Button {
                                    complete(apt)
                                } label: {
                                    Label("Concluir", systemImage: "checkmark.circle")
                                }
                                .tint(Color.healthGreen)
                            }
                    }
                } header: {
                    sectionHeader("Pendentes")
                }
                .listRowBackground(Color.appSurface)
            }

            if !past.isEmpty {
                Section {
                    ForEach(past) { apt in
                        AppointmentRow(appointment: apt)
                    }
                } header: {
                    sectionHeader("Histórico")
                }
                .listRowBackground(Color.appSurface)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.appCaption)
            .tracking(1)
            .textCase(.uppercase)
            .foregroundStyle(.white.opacity(0.4))
    }

    // MARK: - Actions

    private func complete(_ appointment: Appointment) {
        appointment.status = "concluido"

        // Update matching maintenance item
        if let item = car?.maintenanceItems.first(where: { $0.name == appointment.itemName }) {
            item.lastDoneDate = appointment.scheduledDate
            item.lastDoneKm   = car?.currentMileage
        }

        // Log to history
        let record = MaintenanceRecord(
            itemName: appointment.itemName,
            date: appointment.scheduledDate,
            mileage: car?.currentMileage ?? 0
        )
        record.car = car
        car?.records.append(record)

        try? context.save()
    }

    private func cancel(_ appointment: Appointment) {
        appointment.status = "cancelado"
        try? context.save()
    }
}

// MARK: - Row

private struct AppointmentRow: View {
    let appointment: Appointment

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: rowIcon)
                .font(.subheadline)
                .foregroundStyle(statusColor.opacity(0.8))
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 3) {
                Text(appointment.itemName)
                    .font(.appBody)
                    .foregroundStyle(appointment.isCancelled ? .white.opacity(0.35) : .white)
                    .strikethrough(appointment.isCancelled)

                Text(appointment.scheduledDate.formatted(.dateTime.weekday(.wide).day().month().year()))
                    .font(.appCaption)
                    .foregroundStyle(.white.opacity(0.4))

                if !appointment.notes.isEmpty {
                    Text(appointment.notes)
                        .font(.appCaption)
                        .foregroundStyle(.white.opacity(0.3))
                        .lineLimit(1)
                }
            }

            Spacer()

            statusBadge
        }
        .padding(.vertical, 4)
    }

    private var rowIcon: String {
        switch appointment.status {
        case "concluido": return "checkmark.circle.fill"
        case "cancelado": return "xmark.circle.fill"
        default:          return "clock.fill"
        }
    }

    private var statusColor: Color {
        switch appointment.status {
        case "concluido": return .healthGreen
        case "cancelado": return .healthRed
        default:          return .healthYellow
        }
    }

    private var statusBadge: some View {
        let label: String = switch appointment.status {
        case "concluido": "Concluído"
        case "cancelado": "Cancelado"
        default:          "Pendente"
        }
        return Text(label)
            .font(.system(size: 10, weight: .medium))
            .tracking(0.5)
            .foregroundStyle(statusColor)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(statusColor.opacity(0.12))
            .clipShape(Capsule())
    }
}
