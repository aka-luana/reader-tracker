import Foundation

/// Um registro de leitura, já reduzido ao que as regras precisam.
public struct ReadingEntry: Hashable, Sendable {
    public var bookID: UUID
    public var day: Day
    public var pages: Int
    public var minutes: Int

    public init(bookID: UUID, day: Day, pages: Int, minutes: Int) {
        self.bookID = bookID
        self.day = day
        self.pages = pages
        self.minutes = minutes
    }
}

public enum Totals {
    /// Soma de minutos e páginas por dia.
    public static func byDay(_ entries: [ReadingEntry]) -> [Day: (minutes: Int, pages: Int)] {
        var out: [Day: (minutes: Int, pages: Int)] = [:]
        for e in entries {
            let cur = out[e.day] ?? (0, 0)
            out[e.day] = (cur.minutes + e.minutes, cur.pages + e.pages)
        }
        return out
    }
}
