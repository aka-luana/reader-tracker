import Foundation

public enum BookProgress {
    /// Percentual lido (0 a 100). Nil quando o livro não tem total de páginas.
    public static func percent(currentPage: Int, totalPages: Int) -> Int? {
        guard totalPages > 0 else { return nil }
        return min(100, max(0, Int((Double(currentPage) / Double(totalPages) * 100).rounded())))
    }

    /// Estimativa de dias para terminar, no ritmo do próprio livro
    /// (páginas por dia com registro). Nil se não der para estimar.
    public static func estimatedDaysLeft(currentPage: Int, totalPages: Int, entries: [ReadingEntry]) -> Int? {
        let remaining = totalPages - currentPage
        guard totalPages > 0, remaining > 0 else { return nil }
        let pages = entries.reduce(0) { $0 + $1.pages }
        let days = Set(entries.map(\.day)).count
        guard pages > 0, days > 0 else { return nil }
        return Int((Double(remaining) / (Double(pages) / Double(days))).rounded(.up))
    }

    /// Dias do início ao fim, contando os dois extremos.
    public static func daysSpent(from start: Day, to end: Day) -> Int { start.days(until: end) + 1 }
}
