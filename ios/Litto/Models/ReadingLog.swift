import Foundation
import SwiftData
import LittoCore

/// Um registro de leitura de um livro em um dia.
@Model
final class ReadingLog {
    var date: Date = Date()
    var pages: Int = 0
    var minutes: Int = 0
    var note: String = ""
    var book: Book?

    init(book: Book, date: Date = Date(), pages: Int, minutes: Int, note: String = "") {
        self.book = book
        self.date = date
        self.pages = pages
        self.minutes = minutes
        self.note = note
    }

    /// O registro reduzido ao que as regras do LittoCore usam.
    var entry: ReadingEntry? {
        guard let book else { return nil }
        return ReadingEntry(bookID: book.id, day: Day(date), pages: pages, minutes: minutes)
    }
}
