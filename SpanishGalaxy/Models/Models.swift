import Foundation

// MARK: - Язык интерфейса

enum AppLanguage: String, CaseIterable, Identifiable {
    case ru
    case es

    var id: String { rawValue }

    var label: String {
        switch self {
        case .ru: return "Русский"
        case .es: return "Español"
        }
    }
}

// MARK: - Контент курса

struct Word: Codable, Identifiable, Hashable {
    let id: String
    let es: String
    let ru: String
    let categoryId: String
}

struct Category: Codable, Identifiable {
    let id: String
    let titleRu: String
    let titleEs: String
    let icon: String
    let wordIds: [String]
}

struct Level: Codable, Identifiable {
    let id: String
    let titleRu: String
    let titleEs: String
    let descRu: String
    let descEs: String
    let lessonIds: [String]
}

struct Lesson: Codable, Identifiable {
    let id: String
    let levelId: String
    let index: Int
    let titleRu: String
    let titleEs: String
    let theoryRu: String
    let theoryEs: String
    let formula: String
    let wordIds: [String]
    let exerciseIds: [String]
}

enum ExerciseKind: String, Codable {
    case choose
    case reverse
    case listen
    case build
}

struct Exercise: Codable, Identifiable {
    let id: String
    let lessonId: String
    let kind: ExerciseKind
    let promptRu: String
    let promptEs: String
    let audioEs: String?
    let wordId: String?
    let options: [String]?
    let answerId: String?
    let tokens: [String]?
    let answer: String?
}

struct CourseContent: Codable {
    let meta: Meta
    let levels: [Level]
    let categories: [Category]
    let words: [Word]
    let lessons: [Lesson]
    let exercises: [Exercise]

    struct Meta: Codable {
        let title: String
        let version: Int
        let uiLanguages: [String]
        let targetLanguages: [String]
        let note: String?
    }
}

// MARK: - Состояние пользователя

struct UserState: Codable {
    var completedLessons: Set<String> = []
    var learnedWords: Set<String> = []
    var favoriteWords: Set<String> = []
    var hearts: Int = 5
    var hintsLeft: Int = 3
    var isPremium: Bool = false
    var userName: String = ""
    var language: String = AppLanguage.ru.rawValue

    static let maxHearts = 5
}

enum PremiumPlan: String, CaseIterable, Identifiable {
    case month
    case year
    case lifetime

    var id: String { rawValue }

    var productId: String { "spanishgalaxy.premium.\(rawValue)" }

    var titleRu: String {
        switch self {
        case .month: return "1 месяц"
        case .year: return "12 месяцев"
        case .lifetime: return "Навсегда"
        }
    }

    var subtitleRu: String {
        switch self {
        case .month: return "799 ₽ / месяц"
        case .year: return "149 ₽ / месяц (1790 ₽ за год)"
        case .lifetime: return "4990 ₽ один раз"
        }
    }

    var badge: String? {
        switch self {
        case .year: return "−80%"
        case .lifetime: return "Выгодно"
        default: return nil
        }
    }
}
