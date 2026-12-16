import Foundation

public enum RetroPeriod: Sendable {
    case thisYear, last30Days, allTime

    public func contains(_ day: Day, today: Day) -> Bool {
        switch self {
        case .allTime: return true
        case .thisYear: return day.components.year == today.components.year
        case .last30Days:
            let d = day.days(until: today)
            return d >= 0 && d < 30
        }
    }
}

public struct RetroSummary: Equatable, Sendable {
    public var booksFinished: Int
    public var pages: Int
    public var minutes: Int
    public var activeDays: Int
    public var bestStreak: Int
    public var pagesPerActiveDay: Int
}

public struct MonthTotal: Equatable, Sendable {
    public var year: Int
    public var month: Int
    public var pages: Int
}

public enum Retrospective {
    /// `finishedDays`: o dia em que cada livro foi terminado.
    public static func summary(entries: [ReadingEntry], finishedDays: [Day], period: RetroPeriod, today: Day) -> RetroSummary {
        let inPeriod = entries.filter { period.contains($0.day, today: today) }
        let pages = inPeriod.reduce(0) { $0 + $1.pages }
        let minutes = inPeriod.reduce(0) { $0 + $1.minutes }
        let active = Set(inPeriod.map(\.day)).count
        let finished = finishedDays.filter { period.contains($0, today: today) }.count
        return RetroSummary(
            booksFinished: finished, pages: pages, minutes: minutes, activeDays: active,
            bestStreak: StreakCalculator.best(days: Set(entries.map(\.day))),
            pagesPerActiveDay: active == 0 ? 0 : Int((Double(pages) / Double(active)).rounded())
        )
    }

    /// Páginas dos últimos `months` meses, do mais antigo ao mais recente (inclui o mês de hoje).
    public static func monthlyPages(entries: [ReadingEntry], today: Day, months: Int = 12) -> [MonthTotal] {
        let t = today.components
        var slots: [MonthTotal] = []
        for i in stride(from: months - 1, through: 0, by: -1) {
            var y = t.year, m = t.month - i
            while m <= 0 { m += 12; y -= 1 }
            slots.append(MonthTotal(year: y, month: m, pages: 0))
        }
        for e in entries {
            let c = e.day.components
            if let idx = slots.firstIndex(where: { $0.year == c.year && $0.month == c.month }) {
                slots[idx].pages += e.pages
            }
        }
        return slots
    }

    /// Minutos por livro dentro do período, do maior para o menor.
    public static func minutesPerBook(entries: [ReadingEntry], period: RetroPeriod, today: Day) -> [(bookID: UUID, minutes: Int)] {
        var per: [UUID: Int] = [:]
        for e in entries where period.contains(e.day, today: today) { per[e.bookID, default: 0] += e.minutes }
        return per.filter { $0.value > 0 }.map { (bookID: $0.key, minutes: $0.value) }.sorted { $0.minutes > $1.minutes }
    }
}
