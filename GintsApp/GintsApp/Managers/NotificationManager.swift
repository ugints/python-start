import Foundation
import UserNotifications

class NotificationManager: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationManager()

    override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }

    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { _, _ in }
    }

    func schedule(_ reminder: GintsReminder) {
        let content = UNMutableNotificationContent()
        content.title = "Hey Gints!"
        content.body = reminder.title
        content.sound = .default
        if !reminder.notes.isEmpty {
            content.subtitle = reminder.notes
        }

        cancel(reminder)

        if reminder.repeatInterval == .weekdays {
            for weekday in [2, 3, 4, 5, 6] {
                var comps = Calendar.current.dateComponents([.hour, .minute], from: reminder.date)
                comps.weekday = weekday
                let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
                let request = UNNotificationRequest(identifier: "\(reminder.id.uuidString)-wd\(weekday)", content: content, trigger: trigger)
                UNUserNotificationCenter.current().add(request)
            }
        } else {
            var comps: DateComponents
            var repeats = false
            switch reminder.repeatInterval {
            case .none:
                comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminder.date)
            case .daily:
                comps = Calendar.current.dateComponents([.hour, .minute], from: reminder.date)
                repeats = true
            case .weekly:
                comps = Calendar.current.dateComponents([.weekday, .hour, .minute], from: reminder.date)
                repeats = true
            case .monthly:
                comps = Calendar.current.dateComponents([.day, .hour, .minute], from: reminder.date)
                repeats = true
            case .weekdays:
                comps = Calendar.current.dateComponents([.hour, .minute], from: reminder.date)
            }
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: repeats)
            let request = UNNotificationRequest(identifier: reminder.id.uuidString, content: content, trigger: trigger)
            UNUserNotificationCenter.current().add(request)
        }
    }

    func cancel(_ reminder: GintsReminder) {
        var ids = [reminder.id.uuidString]
        ids += (2...6).map { "\(reminder.id.uuidString)-wd\($0)" }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound, .badge])
    }
}
