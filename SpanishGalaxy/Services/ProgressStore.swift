import Foundation
import SwiftUI

final class ProgressStore: ObservableObject {
    @Published var state: UserState {
        didSet { save() }
    }

    private let key = "spanish_galaxy_state_v1"

    init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode(UserState.self, from: data) {
            state = decoded
        } else {
            state = UserState()
        }
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(state) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    var language: AppLanguage {
        get { AppLanguage(rawValue: state.language) ?? .ru }
        set { state.language = newValue.rawValue }
    }

    func isLessonCompleted(_ id: String) -> Bool {
        state.completedLessons.contains(id)
    }

    func completeLesson(_ lesson: Lesson) {
        state.completedLessons.insert(lesson.id)
        state.learnedWords.formUnion(lesson.wordIds)
        if !state.isPremium {
            state.hearts = min(UserState.maxHearts, state.hearts + 1)
        }
    }

    func loseHeart() {
        guard !state.isPremium else { return }
        state.hearts = max(0, state.hearts - 1)
    }

    func refillHearts() {
        state.hearts = UserState.maxHearts
    }

    func useHint() -> Bool {
        guard state.isPremium || state.hintsLeft > 0 else { return false }
        if !state.isPremium {
            state.hintsLeft -= 1
        }
        return true
    }

    func toggleFavorite(_ wordId: String) {
        if state.favoriteWords.contains(wordId) {
            state.favoriteWords.remove(wordId)
        } else {
            state.favoriteWords.insert(wordId)
        }
    }

    func setPremium(_ value: Bool) {
        state.isPremium = value
        if value {
            state.hearts = UserState.maxHearts
            state.hintsLeft = .max
        }
    }

    func reset() {
        state = UserState()
    }

    var totalCompleted: Int { state.completedLessons.count }
    var totalLearnedWords: Int { state.learnedWords.count }
}
