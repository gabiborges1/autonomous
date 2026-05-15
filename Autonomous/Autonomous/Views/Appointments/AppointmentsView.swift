import SwiftUI
import SwiftData

struct AppointmentsView: View {
    @Query private var cars: [Car]

    var appointments: [Appointment] {
        cars.first?.appointments ?? []
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                if appointments.isEmpty {
                    emptyState
                } else {
                    appointmentList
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
            .navigationTitle("Agendamentos")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(Color.appBackground, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    var emptyState: some View {
        VStack(spacing: 20) {
            ZStack {
                Image(systemName: "car.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(.white.opacity(0.15))
                Image(systemName: "clock.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(.white.opacity(0.15))
                    .offset(x: 26, y: -20)
            }

            Text("Parece que você não tem\nnenhum agendamento.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.5))
                .multilineTextAlignment(.center)

            Button(action: {}) {
                Image(systemName: "plus")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(Color.appBackground)
                    .frame(width: 44, height: 44)
                    .background(Color.white)
                    .clipShape(Circle())
            }
        }
    }

    var appointmentList: some View {
        List(appointments) { appointment in
            VStack(alignment: .leading, spacing: 4) {
                Text(appointment.itemName)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white)
                Text(appointment.scheduledDate.formatted(.dateTime.day().month().year()))
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.5))
            }
            .listRowBackground(Color.appSurface)
        }
        .scrollContentBackground(.hidden)
    }
}
