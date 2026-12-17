import Foundation
import SwiftUI

final class ContentService: ObservableObject {
    static let shared = ContentService()

    @Published private(set) var content: CourseContent?
    @Published private(set) var errorMessage: String?

    private(set) var wordsById: [String: Word] = [:]
    private(set) var lessonsById: [String: Lesson] = [:]
    private(set) var exercisesById: [String: Exercise] = [:]
    private(set) var exercisesByLesson: [String: [Exercise]] = [:]
    private(set) var levelByLessonId: [String: Level] = [:]

    init() {
        load()
    }

    func load() {
        guard let url = Bundle.main.url(forResource: "content", withExtension: "json") else {
            errorMessage = "Не найден content.json в бандле приложения"
            return
        }

        do {
            let data = try Data(contentsOf: url)
            let decoded = try JSONDecoder().decode(CourseContent.self, from: data)

            wordsById = Dictionary(uniqueKeysWithValues: decoded.words.map { ($0.id, $0) })
            lessonsById = Dictionary(uniqueKeysWithValues: decoded.lessons.map { ($0.id, $0) })
            exercisesById = Dictionary(uniqueKeysWithValues: decoded.exercises.map { ($0.id, $0) })
            exercisesByLesson = Dictionary(grouping: decoded.exercises, by: \.lessonId)
            levelByLessonId = [:]
            for level in decoded.levels {
                for lid in level.lessonIds {
                    levelByLessonId[lid] = level
                }
            }

            content = decoded
            errorMessage = nil
        } catch {
            errorMessage = "Ошибка загрузки контента: \(error.localizedDescription)"
        }
    }

    func words(in category: Category) -> [Word] {
        category.wordIds.compactMap { wordsById[$0] }
    }

    func words(in lesson: Lesson) -> [Word] {
        lesson.wordIds.compactMap { wordsById[$0] }
    }

    func exercises(for lesson: Lesson) -> [Exercise] {
        let all = exercisesByLesson[lesson.id] ?? []
        return lesson.exerciseIds.compactMap { id in all.first { $0.id == id } }
    }

    func optionWords(for exercise: Exercise) -> [Word] {
        (exercise.options ?? []).compactMap { wordsById[$0] }
    }

    func completedCount(in level: Level, completed: Set<String>) -> Int {
        level.lessonIds.filter { completed.contains($0) }.count
    }
}
