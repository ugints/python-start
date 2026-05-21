import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    @State private var showingQuickAdd = false
    @EnvironmentObject var taskVM: TaskViewModel
    @EnvironmentObject var reminderVM: ReminderViewModel

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                TodayView()
                    .tabItem {
                        Label("Today", systemImage: "sun.max.fill")
                    }
                    .tag(0)

                TasksView()
                    .tabItem {
                        Label("Tasks", systemImage: "checkmark.circle.fill")
                    }
                    .tag(1)

                RemindersView()
                    .tabItem {
                        Label("Reminders", systemImage: "bell.fill")
                    }
                    .tag(2)
            }
            .accentColor(.indigo)

            // Floating quick-add button
            Button {
                showingQuickAdd = true
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 56, height: 56)
                    .background(Color.indigo)
                    .clipShape(Circle())
                    .shadow(color: .indigo.opacity(0.5), radius: 12, x: 0, y: 6)
            }
            .padding(.bottom, 80)
        }
        .sheet(isPresented: $showingQuickAdd) {
            AddTaskView()
                .environmentObject(taskVM)
        }
    }
}
