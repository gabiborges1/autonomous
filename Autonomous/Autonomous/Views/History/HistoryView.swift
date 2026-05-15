import SwiftUI
import SwiftData

struct HistoryView: View {
    @Query private var cars: [Car]

    var currentCar: Car? { cars.first }

    var groupedRecords: [(String, [MaintenanceRecord])] {
        guard let records = currentCar?.records else { return [] }
        let sorted = records.sorted { $0.date > $1.date }
        let grouped = Dictionary(grouping: sorted) { record -> String in
            let cal = Calendar.current
            if cal.isDateInToday(record.date) { return "Hoje" }
            return record.date.formatted(.dateTime.day(.twoDigits).month(.twoDigits).year())
        }
        let order = sorted.map { record -> String in
            let cal = Calendar.current
            if cal.isDateInToday(record.date) { return "Hoje" }
            return record.date.formatted(.dateTime.day(.twoDigits).month(.twoDigits).year())
        }
        var seen = Set<String>()
        let uniqueKeys = order.filter { seen.insert($0).inserted }
        return uniqueKeys.compactMap { key in
            guard let items = grouped[key] else { return nil }
            return (key, items)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 0) {
                        addPastSection
                            .padding()

                        Divider().background(Color.appSurface2)

                        ForEach(groupedRecords, id: \.0) { group in
                            VStack(alignment: .leading, spacing: 0) {
                                Text(group.0)
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.white.opacity(0.5))
                                    .padding(.horizontal)
                                    .padding(.top, 20)
                                    .padding(.bottom, 8)

                                Divider().background(Color.appSurface2)

                                ForEach(group.1) { record in
                                    RecordRow(record: record)
                                    Divider().background(Color.appSurface2)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Histórico")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(Color.appBackground, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: {}) {
                        Image(systemName: "square.and.arrow.down")
                            .foregroundStyle(.white)
                    }
                }
            }
        }
    }

    var addPastSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Adicionar")
                    .font(.headline)
                    .foregroundStyle(.white)
                Spacer()
                Image(systemName: "minus")
                    .foregroundStyle(.white.opacity(0.5))
            }

            Divider().background(Color.appSurface2)

            Text("Selecione as preventivas do passado para ativarmos o controle")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.6))

            Text("Selecione um serviço preventivo")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.7))

            Menu {
                ForEach(currentCar?.maintenanceItems ?? [], id: \.name) { item in
                    Button(item.name) {}
                }
            } label: {
                HStack {
                    Text("Serviços Preventivos")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.4))
                    Spacer()
                    Image(systemName: "chevron.down")
                        .foregroundStyle(.white.opacity(0.4))
                }
                .padding()
                .background(Color.appSurface)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
    }
}

private struct RecordRow: View {
    let record: MaintenanceRecord

    var icon: String {
        record.isSystemEvent ? "car.fill" : "drop.fill"
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.6))
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 2) {
                Text(record.itemName)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white)

                Text("\(Int(record.mileage).formatted()) km")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.5))
            }

            Spacer()

            Circle()
                .fill(Color.appPurple)
                .frame(width: 32, height: 32)
                .overlay {
                    Text("A")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.white)
                }
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
    }
}
