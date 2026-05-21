import SwiftUI

struct TodayView: View {
    @EnvironmentObject var taskVM: TaskViewModel
    @EnvironmentObject var reminderVM: ReminderViewModel
    @State private var showingAddTask = false

    var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12: return "Morning, Gints"
        case 12..<17: return "Afternoon, Gints"
        default: return "Evening, Gints"
        }
    }

    var dateString: String {
        let f = DateFormatter()
        f.dateFormat = "EEEE, MMM d"
        return f.string(from: Date())
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 4) {
                        Text(dateString)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Text(greeting)
                            .font(.system(size: 32, weight: .bold))
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)

                    // Stats row
                    HStack(spacing: 12) {
                        StatCard(value: taskVM.activeTasks.count, label: "Active", color: .indigo)
                        StatCard(value: taskVM.todayTasks.count, label: "Today", color: .blue)
                        StatCard(value: taskVM.overdueTasks.count, label: "Overdue", color: taskVM.overdueTasks.isEmpty ? .green : .red)
                    }
                    .padding(.horizontal)

                    // Overdue
                    if !taskVM.overdueTasks.isEmpty {
                        SectionHeader(title: "Overdue", icon: "exclamationmark.triangle.fill", color: .red)
                        VStack(spacing: 8) {
                            ForEach(taskVM.overdueTasks) { task in
                                TaskRow(task: task, onToggle: { taskVM.toggle(task) }, onDelete: { taskVM.delete(task) })
                            }
                        }
                        .padding(.horizontal)
                    }

                    // Today
                    SectionHeader(title: "Today", icon: "sun.max.fill", color: .orange)
                    if taskVM.todayTasks.isEmpty {
                        EmptyStateSmall(message: taskVM.activeTasks.isEmpty ? "All clear! Add some tasks." : "Nothing due today.")
                            .padding(.horizontal)
                    } else {
                        VStack(spacing: 8) {
                            ForEach(taskVM.todayTasks) { task in
                                TaskRow(task: task, onToggle: { taskVM.toggle(task) }, onDelete: { taskVM.delete(task) })
                            }
                        }
                        .padding(.horizontal)
                    }

                    // Next reminder
                    if let next = reminderVM.upcoming.first {
                        SectionHeader(title: "Next Reminder", icon: "bell.fill", color: .purple)
                        ReminderCard(reminder: next)
                            .padding(.horizontal)
                    }

                    Spacer(minLength: 100)
                }
            }
            .navigationBarHidden(true)
            .background(Color(.systemBackground))
        }
    }
}

struct StatCard: View {
    let value: Int
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text("\(value)")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(color)
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(color.opacity(0.1))
        .cornerRadius(16)
    }
}

struct SectionHeader: View {
    let title: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.subheadline)
            Text(title)
                .font(.headline)
                .foregroundColor(.primary)
        }
        .padding(.horizontal)
    }
}

struct EmptyStateSmall: View {
    let message: String
    var body: some View {
        Text(message)
            .font(.subheadline)
            .foregroundColor(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
    }
}

struct ReminderCard: View {
    let reminder: GintsReminder

    var timeString: String {
        let f = DateFormatter()
        f.dateFormat = "EEE, MMM d · HH:mm"
        return f.string(from: reminder.date)
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(reminder.title)
                    .font(.body)
                    .fontWeight(.medium)
                if !reminder.notes.isEmpty {
                    Text(reminder.notes)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Text(timeString)
                    .font(.caption)
                    .foregroundColor(.purple)
            }
            Spacer()
            Image(systemName: "bell.fill")
                .foregroundColor(.purple)
        }
        .padding()
        .background(Color.purple.opacity(0.1))
        .cornerRadius(12)
    }
}
