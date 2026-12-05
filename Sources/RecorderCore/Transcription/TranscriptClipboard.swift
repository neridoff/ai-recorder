import Foundation

/// «Копировать расшифровку в буфер обмена» (ADR-006 решение 20). В буфер кладётся сам файл
/// transcript.md, как при ⌘C в Finder: чат с нейросетью принимает его вложением.
/// Запись та же, что у «Показать расшифровку в Finder» (готовая обработка в меню).
public enum TranscriptClipboard {
    public enum ReadError: Error, Equatable {
        case missing, empty
    }

    /// transcript.md записи; ошибка, если файла нет или в нём только пробелы.
    public static func file(in dir: URL) throws -> URL {
        let url = dir.appendingPathComponent(TranscriptMarkdown.fileName)
        guard let data = try? Data(contentsOf: url) else { throw ReadError.missing }
        guard !String(decoding: data, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw ReadError.empty
        }
        return url
    }

    /// Подтверждение после копирования (уведомление и строка в меню).
    public static func copiedMessage(title: String) -> String {
        "Расшифровка «\(title)» скопирована в буфер обмена"
    }

    public static func failureMessage(_ error: ReadError, title: String) -> String {
        let reason = error == .missing ? "файла transcript.md нет" : "файл transcript.md пустой"
        return "Не удалось скопировать расшифровку «\(title)»: \(reason)"
    }
}
