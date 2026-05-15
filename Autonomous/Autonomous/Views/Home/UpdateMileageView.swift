import SwiftUI
import SwiftData

struct UpdateMileageView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let car: Car
    @State private var mileageText: String

    init(car: Car) {
        self.car = car
        _mileageText = State(initialValue: "\(Int(car.currentMileage))")
    }

    var newMileage: Double? {
        guard let value = Double(mileageText), value >= car.currentMileage else { return nil }
        return value
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                VStack(spacing: 24) {
                    VStack(spacing: 8) {
                        Text("Quilometragem atual")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.6))

                        HStack(alignment: .lastTextBaseline, spacing: 6) {
                            TextField("", text: $mileageText)
                                .keyboardType(.numberPad)
                                .font(.system(size: 48, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                                .multilineTextAlignment(.center)
                                .frame(maxWidth: 240)

                            Text("km")
                                .font(.title2.weight(.semibold))
                                .foregroundStyle(.white.opacity(0.5))
                        }

                        if newMileage == nil && !mileageText.isEmpty {
                            Text("A quilometragem não pode ser menor que a atual (\(Int(car.currentMileage)) km)")
                                .font(.caption)
                                .foregroundStyle(Color.healthRed)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }
                    }
                    .padding(.top, 48)

                    Spacer()

                    Button("Atualizar") {
                        guard let value = newMileage else { return }
                        car.currentMileage = value
                        try? context.save()
                        dismiss()
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(newMileage == nil)
                    .opacity(newMileage != nil ? 1 : 0.4)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("Atualizar quilometragem")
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
}
