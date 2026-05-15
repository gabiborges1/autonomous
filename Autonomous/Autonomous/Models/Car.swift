import SwiftData
import SwiftUI
import Foundation

@Model
class Car {
    var brand: String
    var model: String
    var year: Int
    var currentMileage: Double
    var dailyKmAverage: Double
    var createdAt: Date
    @Attribute(.externalStorage) var imageData: Data?

    @Relationship(deleteRule: .cascade) var maintenanceItems: [MaintenanceItem] = []
    @Relationship(deleteRule: .cascade) var records: [MaintenanceRecord] = []
    @Relationship(deleteRule: .cascade) var appointments: [Appointment] = []

    init(brand: String, model: String, year: Int, currentMileage: Double, dailyKmAverage: Double) {
        self.brand = brand
        self.model = model
        self.year = year
        self.currentMileage = currentMileage
        self.dailyKmAverage = dailyKmAverage
        self.createdAt = Date()
    }

    var displayName: String { "\(brand) \(model) \(year)" }

    var overallHealthPercent: Double {
        let active = maintenanceItems.filter { $0.isActive }
        guard !active.isEmpty else { return 100 }
        let avgWear = active.map { $0.wearPercent(currentMileage: currentMileage) }.reduce(0, +) / Double(active.count)
        return max(0, 100 - avgWear)
    }

    var healthColor: Color {
        let h = overallHealthPercent
        if h > 60 { return .healthGreen }
        if h > 30 { return .healthYellow }
        return .healthRed
    }

    static func defaultMaintenanceItems() -> [MaintenanceItem] {
        [
            MaintenanceItem(name: "Troca de Óleo e Filtro do Motor",  intervalKm: 10_000, intervalDays: 365),
            MaintenanceItem(name: "Troca do Filtro de Combustível",   intervalKm: 30_000, intervalDays: 730),
            MaintenanceItem(name: "Correia Dentada",                  intervalKm: 60_000, intervalDays: 1460),
            MaintenanceItem(name: "Filtro de Ar",                     intervalKm: 20_000, intervalDays: 365),
            MaintenanceItem(name: "Pastilhas de Freio Dianteiras",    intervalKm: 30_000, intervalDays: 730),
            MaintenanceItem(name: "Fluido de Freio",                  intervalKm: 40_000, intervalDays: 730),
        ]
    }
}
