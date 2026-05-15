import SwiftUI
import SwiftData

@main
struct AutonomousApp: App {
    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
        .modelContainer(for: [Car.self, MaintenanceItem.self, MaintenanceRecord.self, Appointment.self])
    }
}
