import XCTest
@testable import RecorderCore

/// «Копировать расшифровку в буфер обмена» (ADR-006 решение 20): какой файл кладётся в буфер.
final class TranscriptClipboardTests: XCTestCase {
    var dir: URL!

    override func setUpWithError() throws {
        dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: dir)
    }

    private func writeMarkdown(_ text: String) throws {
        try Data(text.utf8).write(to: dir.appendingPathComponent(TranscriptMarkdown.fileName))
    }

    func testFileIsTranscriptMarkdownOfThatRecording() throws {
        try writeMarkdown("# Встреча 05.12.2026 20:05\n\n**Собеседник 1** [00:01]: Привет\n")
        let file = try TranscriptClipboard.file(in: dir)
        XCTAssertEqual(file, dir.appendingPathComponent("transcript.md"))
        XCTAssertTrue(file.isFileURL)
    }

    func testMissingFileThrows() {
        XCTAssertThrowsError(try TranscriptClipboard.file(in: dir)) {
            XCTAssertEqual($0 as? TranscriptClipboard.ReadError, .missing)
        }
    }

    func testEmptyFileThrows() throws {
        try writeMarkdown("  \n")
        XCTAssertThrowsError(try TranscriptClipboard.file(in: dir)) {
            XCTAssertEqual($0 as? TranscriptClipboard.ReadError, .empty)
        }
    }

    func testMessages() {
        XCTAssertEqual(TranscriptClipboard.copiedMessage(title: "Встреча 05.12.2026 20:05"),
                       "Расшифровка «Встреча 05.12.2026 20:05» скопирована в буфер обмена")
        XCTAssertEqual(TranscriptClipboard.failureMessage(.missing, title: "Встреча 05.12.2026 20:05"),
                       "Не удалось скопировать расшифровку «Встреча 05.12.2026 20:05»: файла transcript.md нет")
        XCTAssertEqual(TranscriptClipboard.failureMessage(.empty, title: "Встреча 05.12.2026 20:05"),
                       "Не удалось скопировать расшифровку «Встреча 05.12.2026 20:05»: файл transcript.md пустой")
    }
}
