import SwiftData
import Foundation

@Model
class MaintenanceRecord {
    var itemName: String
    var date: Date
    var mileage: Double
    var notes: String
    var isSystemEvent: Bool
    var car: Car?

    init(itemName: String, date: Date = Date(), mileage: Double,
         notes: String = "", isSystemEvent: Bool = false) {
        self.itemName = itemName
        self.date = date
        self.mileage = mileage
        self.notes = notes
        self.isSystemEvent = isSystemEvent
    }
}
