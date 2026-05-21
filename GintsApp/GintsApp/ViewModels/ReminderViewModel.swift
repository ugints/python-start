import Foundation
import SwiftUI

class ReminderViewModel: ObservableObject {
    @Published var reminders: [GintsReminder] = []
    private let storageKey = "gints_reminders"

    init() { load() }

    func add(_ reminder: GintsReminder) {
        reminders.insert(reminder, at: 0)
        NotificationManager.shared.schedule(reminder)
        save()
    }

    func update(_ reminder: GintsReminder) {
        if let i = reminders.firstIndex(where: { $0.id == reminder.id }) {
            NotificationManager.shared.cancel(reminders[i])
            reminders[i] = reminder
            if reminder.isActive { NotificationManager.shared.schedule(reminder) }
            save()
        }
    }

    func delete(_ reminder: GintsReminder) {
        NotificationManager.shared.cancel(reminder)
        reminders.removeAll { $0.id == reminder.id }
        save()
    }

    func toggle(_ reminder: GintsReminder) {
        if let i = reminders.firstIndex(where: { $0.id == reminder.id }) {
            reminders[i].isActive.toggle()
            if reminders[i].isActive {
                NotificationManager.shared.schedule(reminders[i])
            } else {
                NotificationManager.shared.cancel(reminders[i])
            }
            save()
        }
    }

    var upcoming: [GintsReminder] {
        reminders.filter { $0.isActive && $0.date >= Date() }.sorted { $0.date < $1.date }
    }

    var past: [GintsReminder] {
        reminders.filter { !$0.isActive || $0.date < Date() }.sorted { $0.date > $1.date }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(reminders) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([GintsReminder].self, from: data) {
            reminders = decoded
        }
    }
}
