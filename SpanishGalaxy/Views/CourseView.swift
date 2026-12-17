import SwiftUI

struct CourseView: View {
    @EnvironmentObject private var content: ContentService
    @EnvironmentObject private var progress: ProgressStore

    var body: some View {
        List {
            if let content = content.content {
                Section {
                    ForEach(content.levels) { level in
                        NavigationLink {
                            LessonListView(level: level)
                        } label: {
                            LevelRow(level: level)
                        }
                    }
                } header: {
                    Text(progress.language.text(
                        ru: "Системный курс A0 → A2",
                        es: "Curso sistemático A0 → A2"
                    ))
                } footer: {
                    Text(progress.language.text(
                        ru: "Теория формулами, практика и аудирование от носителя.",
                        es: "Teoría con fórmulas, práctica y audio de nativos."
                    ))
                }
            }
        }
        .navigationTitle(progress.language.text(ru: "Курс", es: "Curso"))
    }
}

private struct LevelRow: View {
    let level: Level
    @EnvironmentObject private var content: ContentService
    @EnvironmentObject private var progress: ProgressStore

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(progress.language == .ru ? Color.sgBlue.opacity(0.15) : Color.sgPurple.opacity(0.15))
                    .frame(width: 52, height: 52)
                Text(level.id)
                    .font(.headline)
                    .foregroundColor(progress.language == .ru ? .sgBlue : .sgPurple)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(progress.language == .ru ? level.titleRu : level.titleEs)
                    .font(.headline)
                Text(progress.language == .ru ? level.descRu : level.descEs)
                    .font(.caption)
                    .foregroundColor(.secondary)

                ProgressView(value: Double(done), total: Double(max(level.lessonIds.count, 1)))
                    .tint(.sgGreen)
            }

            Spacer()

            Text("\(done)/\(level.lessonIds.count)")
                .font(.caption.weight(.semibold))
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 6)
    }

    private var done: Int {
        content.completedCount(in: level, completed: progress.state.completedLessons)
    }
}

struct LessonListView: View {
    let level: Level
    @EnvironmentObject private var content: ContentService
    @EnvironmentObject private var progress: ProgressStore

    var body: some View {
        List {
            ForEach(level.lessonIds, id: \.self) { id in
                if let lesson = content.lessonsById[id] {
                    NavigationLink {
                        LessonView(lesson: lesson)
                    } label: {
                        HStack {
                            Image(systemName: progress.isLessonCompleted(id)
                                  ? "checkmark.circle.fill" : "circle")
                                .foregroundColor(progress.isLessonCompleted(id) ? .sgGreen : .secondary)
                            VStack(alignment: .leading) {
                                Text(progress.language == .ru ? lesson.titleRu : lesson.titleEs)
                                Text(lesson.formula)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(progress.language == .ru ? level.titleRu : level.titleEs)
        .navigationBarTitleDisplayMode(.inline)
    }
}
