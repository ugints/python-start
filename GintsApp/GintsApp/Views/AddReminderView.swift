import SwiftUI

struct AddReminderView: View {
    @EnvironmentObject var reminderVM: ReminderViewModel
    @Environment(\.dismiss) var dismiss

    @State private var title = ""
    @State private var notes = ""
    @State private var date = Date().addingTimeInterval(3600)
    @State private var repeatInterval: RepeatInterval = .none
    @FocusState private var titleFocused: Bool

    var body: some View {
        NavigationView {
            Form {
                Section {
                    TextField("Remind me about...", text: $title, axis: .vertical)
                        .focused($titleFocused)
                    TextField("Notes (optional)", text: $notes, axis: .vertical)
                        .foregroundColor(.secondary)
                }

                Section("When") {
                    DatePicker("Date & Time", selection: $date, minimumDate: Date())
                        .datePickerStyle(.graphical)
                }

                Section("Repeat") {
                    Picker("Repeat", selection: $repeatInterval) {
                        ForEach(RepeatInterval.allCases, id: \.self) { interval in
                            Text(interval.rawValue).tag(interval)
                        }
                    }
                }
            }
            .navigationTitle("New Reminder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                        var reminder = GintsReminder(title: title.trimmingCharacters(in: .whitespaces), date: date)
                        reminder.notes = notes
                        reminder.repeatInterval = repeatInterval
                        reminderVM.add(reminder)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear { titleFocused = true }
        }
    }
}
