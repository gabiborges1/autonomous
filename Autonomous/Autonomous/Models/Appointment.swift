import SwiftData
import Foundation

@Model
class Appointment {
    var itemName: String
    var scheduledDate: Date
    var status: String
    var notes: String
    var car: Car?

    init(itemName: String, scheduledDate: Date,
         status: String = "pendente", notes: String = "") {
        self.itemName = itemName
        self.scheduledDate = scheduledDate
        self.status = status
        self.notes = notes
    }

    var isPending:   Bool { status == "pendente" }
    var isCompleted: Bool { status == "concluido" }
    var isCancelled: Bool { status == "cancelado" }
}
