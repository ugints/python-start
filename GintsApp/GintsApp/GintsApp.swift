import SwiftUI

@main
struct GintsApp: App {
    @StateObject private var taskVM = TaskViewModel()
    @StateObject private var reminderVM = ReminderViewModel()

    init() {
        NotificationManager.shared.requestPermission()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(taskVM)
                .environmentObject(reminderVM)
                .preferredColorScheme(.dark)
        }
    }
}
