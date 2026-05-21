import SwiftUI

struct TasksView: View {
    @EnvironmentObject var taskVM: TaskViewModel
    @State private var showingAdd = false
    @State private var showCompleted = false
    @State private var selectedCategory: TaskCategory? = nil
    @State private var searchText = ""

    var filteredTasks: [GTask] {
        var tasks = taskVM.activeTasks
        if let cat = selectedCategory {
            tasks = tasks.filter { $0.category == cat }
        }
        if !searchText.isEmpty {
            tasks = tasks.filter { $0.title.localizedCaseInsensitiveContains(searchText) }
        }
        return tasks.sorted { a, b in
            let priorityOrder: [TaskPriority] = [.urgent, .high, .medium, .low]
            let ai = priorityOrder.firstIndex(of: a.priority) ?? 3
            let bi = priorityOrder.firstIndex(of: b.priority) ?? 3
            return ai < bi
        }
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Category filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(label: "All", icon: "square.grid.2x2", isSelected: selectedCategory == nil) {
                            selectedCategory = nil
                        }
                        ForEach(TaskCategory.allCases, id: \.self) { cat in
                            FilterChip(label: cat.rawValue, icon: cat.icon, isSelected: selectedCategory == cat) {
                                selectedCategory = selectedCategory == cat ? nil : cat
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                }

                if filteredTasks.isEmpty && taskVM.activeTasks.isEmpty {
                    VStack(spacing: 16) {
                        Spacer()
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.green.opacity(0.6))
                        Text("You're all caught up!")
                            .font(.title3)
                            .fontWeight(.semibold)
                        Text("Tap + to add a task")
                            .foregroundColor(.secondary)
                        Spacer()
                    }
                } else {
                    List {
                        if !filteredTasks.isEmpty {
                            Section {
                                ForEach(filteredTasks) { task in
                                    TaskRow(task: task, onToggle: { taskVM.toggle(task) }, onDelete: { taskVM.delete(task) })
                                        .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                                        .listRowBackground(Color.clear)
                                        .listRowSeparator(.hidden)
                                }
                            }
                        }

                        if !taskVM.completedTasks.isEmpty {
                            Section {
                                Button {
                                    withAnimation { showCompleted.toggle() }
                                } label: {
                                    HStack {
                                        Text("Completed (\(taskVM.completedTasks.count))")
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                        Spacer()
                                        Image(systemName: showCompleted ? "chevron.up" : "chevron.down")
                                            .foregroundColor(.secondary)
                                            .font(.caption)
                                    }
                                }
                                .listRowBackground(Color.clear)

                                if showCompleted {
                                    ForEach(taskVM.completedTasks.prefix(10)) { task in
                                        TaskRow(task: task, onToggle: { taskVM.toggle(task) }, onDelete: { taskVM.delete(task) })
                                            .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                                            .listRowBackground(Color.clear)
                                            .listRowSeparator(.hidden)
                                    }
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                    .searchable(text: $searchText, prompt: "Search tasks")
                }
            }
            .navigationTitle("Tasks")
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
                AddTaskView()
                    .environmentObject(taskVM)
            }
        }
    }
}

struct FilterChip: View {
    let label: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption)
                Text(label)
                    .font(.subheadline)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(isSelected ? Color.indigo : Color(.secondarySystemBackground))
            .foregroundColor(isSelected ? .white : .primary)
            .cornerRadius(20)
        }
    }
}
