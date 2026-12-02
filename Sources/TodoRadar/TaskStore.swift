import Foundation
import Combine

final class TaskStore: ObservableObject {
    @Published var tasks: [TodoTask] = [] {
        didSet { save() }
    }

    private let fileURL: URL

    init() {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("TodoRadar", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        fileURL = dir.appendingPathComponent("tasks.json")
        load()
    }

    var sortedTasks: [TodoTask] {
        tasks.sorted { $0.score > $1.score }
    }

    func add(title: String, preference: Double, urgency: Double, difficulty: Double) {
        tasks.append(TodoTask(title: title, preference: preference, urgency: urgency, difficulty: difficulty))
    }

    func remove(_ task: TodoTask) {
        tasks.removeAll { $0.id == task.id }
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let decoded = try? JSONDecoder().decode([TodoTask].self, from: data) else { return }
        tasks = decoded
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(tasks) else { return }
        try? data.write(to: fileURL)
    }
}
