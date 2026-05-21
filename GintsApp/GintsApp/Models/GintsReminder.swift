import Foundation

enum RepeatInterval: String, Codable, CaseIterable {
    case none = "Never"
    case daily = "Daily"
    case weekdays = "Weekdays"
    case weekly = "Weekly"
    case monthly = "Monthly"
}

struct GintsReminder: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var notes: String = ""
    var date: Date
    var repeatInterval: RepeatInterval = .none
    var isActive: Bool = true
    var createdAt: Date = Date()
}
