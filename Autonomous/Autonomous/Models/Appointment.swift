import SwiftData
import Foundation

@Model
class Appointment {
    var itemName: String
    var scheduledDate: Date
    var status: String
    var car: Car?

    init(itemName: String, scheduledDate: Date, status: String = "pendente") {
        self.itemName = itemName
        self.scheduledDate = scheduledDate
        self.status = status
    }
}
