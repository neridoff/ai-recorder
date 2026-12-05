import XCTest
@testable import AIRecorder

/// Верхний блок меню (E5.1, ADR-006 решение 8): запуска расшифровки там нет, только
/// «Отменить расшифровку», «Показать расшифровку в Finder» и сразу под ним «Копировать расшифровку
/// в буфер обмена» (ADR-006 решение 20).
final class MenuViewTests: XCTestCase {
    func testTopBlockHasNoLaunchButtons() {
        let states: [RecorderController.Transcription] = [.none, .running(0.3), .diarizing(0.5),
                                                          .done(segments: 3, speakers: 1), .empty, .failed("x")]
        for state in states {
            let titles = MenuView.processingActions(state).map(\.rawValue)
            XCTAssertTrue(titles.allSatisfy { ["Отменить расшифровку", "Показать расшифровку в Finder",
                                                     "Копировать расшифровку в буфер обмена"].contains($0) }, "\(state)")
            XCTAssertFalse(titles.contains { $0.contains("Расшифровать") || $0.contains("Повторить") }, "\(state)")
        }
        XCTAssertEqual(MenuView.processingActions(.running(0)), [.cancel])
        XCTAssertEqual(MenuView.processingActions(.done(segments: 1, speakers: 1)), [.reveal, .copy])
        XCTAssertEqual(MenuView.processingActions(.failed("x")), [])
    }

    /// Длинное сообщение переносится по словам, а не растягивает меню и не обрезается «…».
    func testLongMessageWrapsByWords() {
        let text = "Нет разрешения «Запись экрана и системного звука». Включите AI Recorder в Системных настройках и перезапустите приложение."
        let lines = MenuView.messageLines(text)
        XCTAssertGreaterThan(lines.count, 1)
        XCTAssertTrue(lines.allSatisfy { $0.count <= MenuView.messageWidth }, "\(lines)")
        XCTAssertEqual(lines.joined(separator: " "), text)
    }

    func testShortMessageIsOneLine() {
        XCTAssertEqual(MenuView.messageLines("Расшифровка пустая, аудио сохранено"), ["Расшифровка пустая, аудио сохранено"])
    }

    func testOverlongWordStaysWhole() {
        let word = String(repeating: "я", count: MenuView.messageWidth + 5)
        XCTAssertEqual(MenuView.messageLines("ошибка: \(word) конец"), ["ошибка:", word, "конец"])
    }

    func testEmptyResultDoesNotShowErrorIcon() {
        XCTAssertEqual(MenuBarIconState.resolve(phase: .idle, transcription: .empty, showsFailure: false), .idle)
    }
}
