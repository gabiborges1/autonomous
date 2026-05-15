import SwiftUI
import SwiftData

struct AddSymptomView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let car: Car

    @State private var description = ""
    @State private var category = Category.outros

    enum Category: String, CaseIterable {
        case motor      = "Motor"
        case freios     = "Freios"
        case suspensao  = "Suspensão"
        case eletrica   = "Elétrica"
        case outros     = "Outros"

        var icon: String {
            switch self {
            case .motor:     return "engine.combustion"
            case .freios:    return "car.rear.and.tire.marks"
            case .suspensao: return "car.rear.road.lane.dashed"
            case .eletrica:  return "bolt.fill"
            case .outros:    return "wrench.fill"
            }
        }
    }

    var canSave: Bool { !description.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Categoria")
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.6))

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 10) {
                                    ForEach(Category.allCases, id: \.self) { cat in
                                        Button(action: { category = cat }) {
                                            HStack(spacing: 6) {
                                                Image(systemName: cat.icon)
                                                    .font(.caption)
                                                Text(cat.rawValue)
                                                    .font(.subheadline.weight(.medium))
                                            }
                                            .foregroundStyle(category == cat ? Color.appBackground : .white)
                                            .padding(.horizontal, 14)
                                            .padding(.vertical, 8)
                                            .background(category == cat ? Color.white : Color.appSurface)
                                            .clipShape(Capsule())
                                        }
                                    }
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            Text("Descreva o sintoma")
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.6))

                            TextEditor(text: $description)
                                .frame(minHeight: 140)
                                .padding(12)
                                .background(Color.appSurface)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .foregroundStyle(.white)
                                .scrollContentBackground(.hidden)
                                .overlay(alignment: .topLeading) {
                                    if description.isEmpty {
                                        Text("Ex: barulho ao frear, vibração no volante...")
                                            .foregroundStyle(.white.opacity(0.3))
                                            .font(.subheadline)
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 20)
                                            .allowsHitTesting(false)
                                    }
                                }
                        }

                        Button("Registrar sintoma") {
                            saveSymptom()
                        }
                        .buttonStyle(PrimaryButtonStyle())
                        .disabled(!canSave)
                        .opacity(canSave ? 1 : 0.4)
                    }
                    .padding(24)
                }
            }
            .navigationTitle("Adicionar sintoma")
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

    private func saveSymptom() {
        let record = MaintenanceRecord(
            itemName: "[\(category.rawValue)] \(description.trimmingCharacters(in: .whitespaces))",
            mileage: car.currentMileage,
            notes: description,
            isSystemEvent: false
        )
        record.car = car
        car.records.append(record)
        try? context.save()
        dismiss()
    }
}
