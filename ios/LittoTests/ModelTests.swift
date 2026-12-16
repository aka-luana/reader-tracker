import XCTest
import SwiftData
import LittoCore
@testable import Litto

@MainActor
final class ModelTests: XCTestCase {
    func testLogMapsToEntry() throws {
        let container = try ModelContainer(
            for: Book.self, ReadingLog.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let context = container.mainContext
        let book = Book(title: "Dom Casmurro", totalPages: 200)
        context.insert(book)
        let log = ReadingLog(book: book, pages: 30, minutes: 25)
        context.insert(log)

        let entry = try XCTUnwrap(log.entry)
        XCTAssertEqual(entry.bookID, book.id)
        XCTAssertEqual(entry.pages, 30)
        XCTAssertEqual(entry.minutes, 25)
        XCTAssertEqual(entry.day, Day(.now))
    }

    func testDeletingBookDeletesItsLogs() throws {
        let container = try ModelContainer(
            for: Book.self, ReadingLog.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let context = container.mainContext
        let book = Book(title: "Sapiens")
        context.insert(book)
        context.insert(ReadingLog(book: book, pages: 10, minutes: 10))
        try context.save()

        context.delete(book)
        try context.save()
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<ReadingLog>()), 0)
    }
}
