import SwiftUI
import SwiftData

struct AddVehicleView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @AppStorage("userName") private var userName = "Usuário"

    @State private var currentStep = 0
    @State private var brand = ""
    @State private var model = ""
    @State private var year = Calendar.current.component(.year, from: Date())
    @State private var currentMileage = ""
    @State private var dailyKmAvg = ""
    @State private var ownerName = ""

    private let totalSteps = 4
    private let years = Array(stride(from: Calendar.current.component(.year, from: Date()), through: 1970, by: -1))
    private let brands = ["Chevrolet", "Fiat", "Ford", "Honda", "Hyundai",
                          "Kia", "Nissan", "Peugeot", "Renault", "Toyota",
                          "Volkswagen", "Outro"]

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                VStack(spacing: 0) {
                    progressDots
                        .padding(.top, 8)
                        .padding(.bottom, 32)

                    stepContent
                        .frame(maxHeight: .infinity, alignment: .top)

                    continueButton
                        .padding(.bottom, 24)
                }
                .padding(.horizontal, 24)
            }
            .navigationTitle("Informações do veículo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(action: { currentStep == 0 ? dismiss() : goBack() }) {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                            Text("Voltar")
                        }
                        .foregroundStyle(.white)
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Progress

    var progressDots: some View {
        HStack(spacing: 8) {
            ForEach(0..<totalSteps, id: \.self) { i in
                RoundedRectangle(cornerRadius: 4)
                    .fill(i <= currentStep ? Color.white : Color.appSurface2)
                    .frame(width: i == currentStep ? 32 : 20, height: 6)
                    .animation(.spring(duration: 0.3), value: currentStep)
            }
        }
    }

    // MARK: - Steps

    @ViewBuilder
    var stepContent: some View {
        switch currentStep {
        case 0: step1
        case 1: step2
        case 2: step3
        case 3: step4
        default: EmptyView()
        }
    }

    var step1: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Obrigatórias")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.6))

            DropdownField(label: "Marca", selection: $brand, options: brands)

            TextField("", text: $model, prompt: Text("Modelo").foregroundStyle(.white.opacity(0.4)))
                .fieldStyle()

            HStack(spacing: 12) {
                YearPicker(selection: $year, years: years)
                TextField("", text: $currentMileage,
                          prompt: Text("Quilometragem atual").foregroundStyle(.white.opacity(0.4)))
                    .keyboardType(.numberPad)
                    .fieldStyle()
            }

            TextField("", text: $dailyKmAvg,
                      prompt: Text("Quilometragem média diária").foregroundStyle(.white.opacity(0.4)))
                .keyboardType(.numberPad)
                .fieldStyle()
        }
    }

    var step2: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Seu nome")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.6))

            TextField("", text: $ownerName,
                      prompt: Text("Como você quer ser chamado?").foregroundStyle(.white.opacity(0.4)))
                .fieldStyle()
                .autocorrectionDisabled()
        }
    }

    var step3: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Histórico de manutenção")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.6))

            Text("Você poderá registrar serviços anteriores na tela de Histórico.")
                .font(.body)
                .foregroundStyle(.white.opacity(0.7))
                .lineSpacing(4)
        }
    }

    var step4: some View {
        VStack(alignment: .center, spacing: 20) {
            LogoView(size: 48)
                .frame(maxWidth: .infinity)
                .padding(.top, 32)

            Text("Tudo pronto!")
                .font(.title.bold())
                .foregroundStyle(.white)

            if !brand.isEmpty, !model.isEmpty {
                Text("Seu \(brand) \(model) \(year) foi cadastrado.")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
            }
        }
    }

    // MARK: - Button

    var continueButton: some View {
        Button(action: advance) {
            Text(currentStep < totalSteps - 1 ? "Continuar" : "Começar")
        }
        .buttonStyle(PrimaryButtonStyle())
        .disabled(!canAdvance)
        .opacity(canAdvance ? 1 : 0.5)
    }

    var canAdvance: Bool {
        switch currentStep {
        case 0: return !brand.isEmpty && !model.isEmpty && !currentMileage.isEmpty
        default: return true
        }
    }

    func advance() {
        if currentStep < totalSteps - 1 {
            withAnimation { currentStep += 1 }
        } else {
            saveAndDismiss()
        }
    }

    func goBack() {
        withAnimation { currentStep -= 1 }
    }

    func saveAndDismiss() {
        let km = Double(currentMileage) ?? 0
        let daily = Double(dailyKmAvg) ?? 0
        let car = Car(brand: brand, model: model, year: year,
                      currentMileage: km, dailyKmAverage: daily)

        let items = Car.defaultMaintenanceItems()
        for item in items {
            item.car = car
            car.maintenanceItems.append(item)
        }

        let welcome = MaintenanceRecord(
            itemName: "Bem-vindo ao Autonomous!",
            mileage: km,
            isSystemEvent: true
        )
        let registration = MaintenanceRecord(
            itemName: "Seu \(brand) \(model) \(year) foi registrado",
            mileage: km,
            isSystemEvent: true
        )
        welcome.car = car
        registration.car = car
        car.records.append(contentsOf: [registration, welcome])

        if !ownerName.isEmpty { userName = ownerName }

        context.insert(car)
        dismiss()
    }
}

// MARK: - Helper Components

private struct DropdownField: View {
    let label: String
    @Binding var selection: String
    let options: [String]

    var body: some View {
        Menu {
            ForEach(options, id: \.self) { option in
                Button(option) { selection = option }
            }
        } label: {
            HStack {
                Text(selection.isEmpty ? label : selection)
                    .foregroundStyle(selection.isEmpty ? .white.opacity(0.4) : .white)
                Spacer()
                Image(systemName: "chevron.down")
                    .foregroundStyle(.white.opacity(0.4))
            }
            .fieldStyle()
        }
    }
}

private struct YearPicker: View {
    @Binding var selection: Int
    let years: [Int]

    var body: some View {
        Menu {
            ForEach(years, id: \.self) { y in
                Button("\(y)") { selection = y }
            }
        } label: {
            HStack {
                Text("\(selection)")
                    .foregroundStyle(.white)
                Image(systemName: "chevron.down")
                    .foregroundStyle(.white.opacity(0.4))
            }
            .fieldStyle()
        }
    }
}

private extension View {
    func fieldStyle() -> some View {
        self
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .background(Color.appSurface)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .foregroundStyle(.white)
    }
}
