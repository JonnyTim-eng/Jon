import XCTest
@testable import SpanishGalaxy

final class ContentTests: XCTestCase {
    func testContentLoadsAndHasExpectedSize() throws {
        let bundle = Bundle(for: ContentTests.self)
        guard let url = bundle.url(forResource: "content", withExtension: "json") else {
            XCTFail("content.json не найден в тестовом бандле")
            return
        }

        let data = try Data(contentsOf: url)
        let decoded = try JSONDecoder().decode(CourseContent.self, from: data)

        XCTAssertEqual(decoded.levels.count, 3)
        XCTAssertEqual(decoded.lessons.count, 50)
        XCTAssertEqual(decoded.categories.count, 20)
        XCTAssertGreaterThan(decoded.words.count, 250)
        XCTAssertGreaterThan(decoded.exercises.count, 1000)
    }

    func testEveryExerciseReferencesExistingWord() throws {
        let bundle = Bundle(for: ContentTests.self)
        guard let url = bundle.url(forResource: "content", withExtension: "json") else {
            XCTFail("content.json не найден")
            return
        }
        let data = try Data(contentsOf: url)
        let decoded = try JSONDecoder().decode(CourseContent.self, from: data)
        let ids = Set(decoded.words.map(\.id))

        for exercise in decoded.exercises {
            if let wordId = exercise.wordId {
                XCTAssertTrue(ids.contains(wordId), "Упражнение \(exercise.id) ссылается на несуществующее слово")
            }
            for option in exercise.options ?? [] {
                XCTAssertTrue(ids.contains(option), "Упражнение \(exercise.id) имеет неизвестный вариант")
            }
        }
    }
}
