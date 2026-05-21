import Foundation
import SwiftUI

class TaskViewModel: ObservableObject {
    @Published var tasks: [GTask] = []
    private let storageKey = "gints_tasks"

    init() { load() }

    func add(_ task: GTask) {
        tasks.insert(task, at: 0)
        save()
    }

    func update(_ task: GTask) {
        if let i = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[i] = task
            save()
        }
    }

    func delete(_ task: GTask) {
        tasks.removeAll { $0.id == task.id }
        save()
    }

    func toggle(_ task: GTask) {
        if let i = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[i].isCompleted.toggle()
            tasks[i].completedAt = tasks[i].isCompleted ? Date() : nil
            save()
        }
    }

    var todayTasks: [GTask] { tasks.filter { $0.isDueToday && !$0.isCompleted } }
    var overdueTasks: [GTask] { tasks.filter { $0.isOverdue } }
    var activeTasks: [GTask] { tasks.filter { !$0.isCompleted } }
    var completedTasks: [GTask] { tasks.filter { $0.isCompleted }.sorted { ($0.completedAt ?? Date()) > ($1.completedAt ?? Date()) } }

    private func save() {
        if let data = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([GTask].self, from: data) {
            tasks = decoded
        }
    }
}
