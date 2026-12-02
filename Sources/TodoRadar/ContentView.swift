import SwiftUI

struct ContentView: View {
    @StateObject private var store = TaskStore()
    @State private var title = ""
    @State private var preference: Double = 3
    @State private var urgency: Double = 3
    @State private var difficulty: Double = 3

    var body: some View {
        HSplitView {
            addForm
                .frame(minWidth: 280, idealWidth: 300, maxWidth: 340)

            taskList
                .frame(minWidth: 380)
        }
        .frame(minWidth: 720, minHeight: 500)
    }

    private var addForm: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("오늘 할일 추가")
                .font(.title2.bold())

            TextField("할일 제목", text: $title)
                .textFieldStyle(.roundedBorder)
                .onSubmit(addTask)

            VStack(spacing: 14) {
                sliderRow(label: "선호도", value: $preference, color: .pink)
                sliderRow(label: "긴급성", value: $urgency, color: .orange)
                sliderRow(label: "난이도", value: $difficulty, color: .purple)
            }

            RadarChartView(preference: preference, urgency: urgency, difficulty: difficulty, size: 170)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 4)

            HStack {
                Text("예상 점수")
                    .foregroundStyle(.secondary)
                Spacer()
                Text(String(format: "%.1f", previewScore))
                    .font(.title3.bold().monospacedDigit())
                    .foregroundStyle(Color.accentColor)
            }

            Button(action: addTask) {
                Label("추가하기", systemImage: "plus.circle.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)

            Spacer()
        }
        .padding(20)
    }

    private var taskList: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("할일 목록")
                    .font(.title2.bold())
                Spacer()
                Text("\(store.tasks.count)개 · 점수 높은 순")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(20)

            Divider()

            if store.sortedTasks.isEmpty {
                emptyState
            } else {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(Array(store.sortedTasks.enumerated()), id: \.element.id) { index, task in
                            TaskRow(rank: index + 1, task: task) {
                                store.remove(task)
                            }
                        }
                    }
                    .padding(20)
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "checkmark.seal")
                .font(.system(size: 42))
                .foregroundStyle(.tertiary)
            Text("아직 할일이 없어요")
                .foregroundStyle(.secondary)
            Text("왼쪽에서 할일을 추가해보세요")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var previewScore: Double {
        let sinTheta = sin(2 * Double.pi / 3)
        let easiness = TodoTask.scaleMax + 1 - difficulty
        return 0.5 * sinTheta * (preference * urgency + urgency * easiness + easiness * preference)
    }

    private func sliderRow(label: String, value: Binding<Double>, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(label).font(.subheadline)
                Spacer()
                Text(String(format: "%.0f", value.wrappedValue))
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(color)
            }
            Slider(value: value, in: 1...5, step: 1)
                .tint(color)
        }
    }

    private func addTask() {
        let trimmed = title.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        store.add(title: trimmed, preference: preference, urgency: urgency, difficulty: difficulty)
        title = ""
        preference = 3
        urgency = 3
        difficulty = 3
    }
}

struct TaskRow: View {
    let rank: Int
    let task: TodoTask
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle().fill(rankColor.opacity(0.15)).frame(width: 32, height: 32)
                Text("\(rank)").font(.headline).foregroundStyle(rankColor)
            }

            RadarChartView(
                preference: task.preference,
                urgency: task.urgency,
                difficulty: task.difficulty,
                size: 72,
                fillColor: rankColor,
                showLabels: false
            )

            VStack(alignment: .leading, spacing: 6) {
                Text(task.title).font(.headline)
                HStack(spacing: 8) {
                    statTag("선호 \(Int(task.preference))", .pink)
                    statTag("긴급 \(Int(task.urgency))", .orange)
                    statTag("난이도 \(Int(task.difficulty))", .purple)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(String(format: "%.1f", task.score))
                    .font(.title3.bold().monospacedDigit())
                Text("점").font(.caption2).foregroundStyle(.secondary)
            }

            Button(action: onDelete) {
                Image(systemName: "trash")
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color(nsColor: .controlBackgroundColor)))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(rank == 1 ? rankColor.opacity(0.6) : Color.clear, lineWidth: 2)
        )
    }

    private var rankColor: Color {
        switch rank {
        case 1: return .red
        case 2: return .orange
        case 3: return .yellow
        default: return .accentColor
        }
    }

    private func statTag(_ text: String, _ color: Color) -> some View {
        Text(text)
            .font(.caption2.weight(.medium))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(Capsule().fill(color.opacity(0.15)))
            .foregroundStyle(color)
    }
}
