import SwiftData
import SwiftUI
import Foundation

@Model
class MaintenanceItem {
    var name: String
    var intervalKm: Double
    var intervalDays: Int
    var lastDoneKm: Double?
    var lastDoneDate: Date?
    var isActive: Bool
    var car: Car?

    init(name: String, intervalKm: Double, intervalDays: Int,
         lastDoneKm: Double? = nil, lastDoneDate: Date? = nil, isActive: Bool = false) {
        self.name = name
        self.intervalKm = intervalKm
        self.intervalDays = intervalDays
        self.lastDoneKm = lastDoneKm
        self.lastDoneDate = lastDoneDate
        self.isActive = isActive
    }

    func wearPercent(currentMileage: Double) -> Double {
        var kmWear = 0.0
        var daysWear = 0.0

        if let km = lastDoneKm, km > 0 {
            kmWear = (currentMileage - km) / intervalKm * 100
        }
        if let date = lastDoneDate {
            let days = Date().timeIntervalSince(date) / 86400
            daysWear = days / Double(intervalDays) * 100
        }
        return min(max(kmWear, daysWear), 100)
    }

    func healthColor(currentMileage: Double) -> Color {
        let wear = wearPercent(currentMileage: currentMileage)
        if wear >= 80 { return .healthRed }
        if wear >= 50 { return .healthYellow }
        return .healthGreen
    }

    var nextDueDate: Date? {
        guard let date = lastDoneDate else { return nil }
        return Calendar.current.date(byAdding: .day, value: intervalDays, to: date)
    }

    func nextDueKm(currentMileage: Double) -> Double? {
        guard let km = lastDoneKm else { return nil }
        return km + intervalKm
    }
}
