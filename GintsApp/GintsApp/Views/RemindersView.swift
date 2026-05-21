import SwiftUI

struct RemindersView: View {
    @EnvironmentObject var reminderVM: ReminderViewModel
    @State private var showingAdd = false

    var body: some View {
        NavigationView {
            Group {
                if reminderVM.reminders.isEmpty {
                    VStack(spacing: 16) {
                        Spacer()
                        Image(systemName: "bell.slash")
                            .font(.system(size: 60))
                            .foregroundColor(.secondary.opacity(0.5))
                        Text("No reminders yet")
                            .font(.title3)
                            .fontWeight(.semibold)
                        Text("Tap + to add a reminder")
                            .foregroundColor(.secondary)
                        Spacer()
                    }
                } else {
                    List {
                        if !reminderVM.upcoming.isEmpty {
                            Section("Upcoming") {
                                ForEach(reminderVM.upcoming) { reminder in
                                    ReminderRow(reminder: reminder,
                                        onToggle: { reminderVM.toggle(reminder) },
                                        onDelete: { reminderVM.delete(reminder) })
                                }
                            }
                        }

                        if !reminderVM.past.isEmpty {
                            Section("Past / Inactive") {
                                ForEach(reminderVM.past) { reminder in
                                    ReminderRow(reminder: reminder,
                                        onToggle: { reminderVM.toggle(reminder) },
                                        onDelete: { reminderVM.delete(reminder) })
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Reminders")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAdd = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAdd) {
                AddReminderView()
                    .environmentObject(reminderVM)
            }
        }
    }
}

struct ReminderRow: View {
    let reminder: GintsReminder
    let onToggle: () -> Void
    let onDelete: () -> Void

    var timeString: String {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f.string(from: reminder.date)
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Button(action: onToggle) {
                Image(systemName: reminder.isActive ? "bell.fill" : "bell.slash")
                    .font(.system(size: 20))
                    .foregroundColor(reminder.isActive ? .purple : .secondary)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 4) {
                Text(reminder.title)
                    .font(.body)
                    .foregroundColor(reminder.isActive ? .primary : .secondary)

                Text(timeString)
                    .font(.caption)
                    .foregroundColor(.secondary)

                if reminder.repeatInterval != .none {
                    Label(reminder.repeatInterval.rawValue, systemImage: "arrow.clockwise")
                        .font(.caption2)
                        .foregroundColor(.purple)
                }

                if !reminder.notes.isEmpty {
                    Text(reminder.notes)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()
        }
        .padding(.vertical, 4)
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive, action: onDelete) {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}
