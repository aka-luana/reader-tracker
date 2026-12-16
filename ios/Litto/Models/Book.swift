import Foundation
import SwiftData

/// Um livro. Todos os campos têm valor padrão, o que deixa a sincronização com iCloud
/// possível no futuro sem trocar o modelo.
@Model
final class Book {
    var id: UUID = UUID()
    var title: String = ""
    var author: String = ""
    var totalPages: Int = 0          // 0 = desconhecido
    var currentPage: Int = 0
    var startedAt: Date = Date()
    var finishedAt: Date?            // nil = ainda lendo
    var rating: Int = 0              // 0 a 5
    var colorIndex: Int = 0          // cor da lombada

    @Relationship(deleteRule: .cascade, inverse: \ReadingLog.book)
    var logs: [ReadingLog]? = []

    init(title: String, author: String = "", totalPages: Int = 0, currentPage: Int = 0, colorIndex: Int = 0) {
        self.title = title
        self.author = author
        self.totalPages = totalPages
        self.currentPage = currentPage
        self.colorIndex = colorIndex
    }

    var isFinished: Bool { finishedAt != nil }
}
