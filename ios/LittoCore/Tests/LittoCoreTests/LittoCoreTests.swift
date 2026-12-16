import XCTest
@testable import LittoCore

final class LittoCoreTests: XCTestCase {
    private let today = Day(ordinal: 20_000)
    private func days(_ ago: [Int]) -> Set<Day> { Set(ago.map { today.adding(days: -$0) }) }
    private let book = UUID()
    private func entry(_ ago: Int, pages: Int = 10, minutes: Int = 20, book: UUID? = nil) -> ReadingEntry {
        ReadingEntry(bookID: book ?? self.book, day: today.adding(days: -ago), pages: pages, minutes: minutes)
    }

    // MARK: Day

    func testDayFromDateIsStableAcrossTimeZones() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "America/Sao_Paulo")!
        let late = cal.date(from: DateComponents(year: 2026, month: 12, day: 16, hour: 23, minute: 59))!
        let early = cal.date(from: DateComponents(year: 2026, month: 12, day: 16, hour: 0, minute: 1))!
        XCTAssertEqual(Day(late, calendar: cal), Day(early, calendar: cal))
        XCTAssertEqual(Day(late, calendar: cal).components.day, 16)
        XCTAssertEqual(Day(late, calendar: cal).adding(days: 1).components.day, 17)
    }

    func testDayWeekday() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        let wed = cal.date(from: DateComponents(year: 2026, month: 12, day: 16))!
        XCTAssertEqual(Day(wed, calendar: cal).components.weekday, 4) // quarta
    }

    // MARK: Sequência

    func testCurrentStreak() {
        let cases: [(ago: [Int], expected: Int)] = [
            ([], 0),
            ([0], 1),
            ([0, 1, 2], 3),
            ([1, 2], 2),       // hoje ainda aberto não quebra
            ([2, 3], 0),       // faltou ontem
            ([0, 1, 3], 2),    // buraco em 2
        ]
        for c in cases {
            XCTAssertEqual(StreakCalculator.current(days: days(c.ago), today: today), c.expected, "dias \(c.ago)")
        }
    }

    func testBestStreak() {
        XCTAssertEqual(StreakCalculator.best(days: []), 0)
        XCTAssertEqual(StreakCalculator.best(days: days([0, 1, 5, 6, 7, 8, 20])), 4)
        XCTAssertEqual(StreakCalculator.best(days: days([3])), 1)
    }

    // MARK: Mapa de calor

    func testHeatLevel() {
        XCTAssertEqual(HeatLevel(minutes: 0, pages: 0, goal: 20, hasEntry: false), .none)
        XCTAssertEqual(HeatLevel(minutes: 5, pages: 2, goal: 20, hasEntry: true), .low)
        XCTAssertEqual(HeatLevel(minutes: 10, pages: 2, goal: 20, hasEntry: true), .medium)
        XCTAssertEqual(HeatLevel(minutes: 3, pages: 12, goal: 20, hasEntry: true), .medium)
        XCTAssertEqual(HeatLevel(minutes: 20, pages: 0, goal: 20, hasEntry: true), .high)
        XCTAssertEqual(HeatLevel(minutes: 30, pages: 0, goal: 20, hasEntry: true), .veryHigh)
    }

    // MARK: Livro

    func testPercent() {
        XCTAssertNil(BookProgress.percent(currentPage: 10, totalPages: 0))
        XCTAssertEqual(BookProgress.percent(currentPage: 30, totalPages: 200), 15)
        XCTAssertEqual(BookProgress.percent(currentPage: 300, totalPages: 200), 100)
    }

    func testEstimatedDaysLeft() {
        // 30 págs em 1 dia, faltam 170: ceil(170 / 30) = 6
        XCTAssertEqual(BookProgress.estimatedDaysLeft(currentPage: 30, totalPages: 200, entries: [entry(0, pages: 30)]), 6)
        XCTAssertNil(BookProgress.estimatedDaysLeft(currentPage: 30, totalPages: 200, entries: []))
        XCTAssertNil(BookProgress.estimatedDaysLeft(currentPage: 200, totalPages: 200, entries: [entry(0)]))
        XCTAssertNil(BookProgress.estimatedDaysLeft(currentPage: 0, totalPages: 0, entries: [entry(0)]))
    }

    func testDaysSpentCountsBothEnds() {
        XCTAssertEqual(BookProgress.daysSpent(from: today, to: today), 1)
        XCTAssertEqual(BookProgress.daysSpent(from: today.adding(days: -4), to: today), 5)
    }

    // MARK: Retrospectiva

    func testSummaryAllTime() {
        let entries = [entry(0, pages: 10, minutes: 20), entry(1, pages: 30, minutes: 25), entry(1, pages: 5, minutes: 5), entry(10, pages: 15, minutes: 30)]
        let s = Retrospective.summary(entries: entries, finishedDays: [today], period: .allTime, today: today)
        XCTAssertEqual(s, RetroSummary(booksFinished: 1, pages: 60, minutes: 80, activeDays: 3, bestStreak: 2, pagesPerActiveDay: 20))
    }

    func testPeriodLast30DaysExcludesOlder() {
        let entries = [entry(0), entry(29), entry(30)]
        let s = Retrospective.summary(entries: entries, finishedDays: [], period: .last30Days, today: today)
        XCTAssertEqual(s.activeDays, 2)
    }

    func testSummaryEmpty() {
        let s = Retrospective.summary(entries: [], finishedDays: [], period: .thisYear, today: today)
        XCTAssertEqual(s, RetroSummary(booksFinished: 0, pages: 0, minutes: 0, activeDays: 0, bestStreak: 0, pagesPerActiveDay: 0))
    }

    func testMonthlyPagesHasTwelveSlotsOldestFirst() {
        let m = Retrospective.monthlyPages(entries: [entry(0, pages: 7), entry(40, pages: 3)], today: today)
        XCTAssertEqual(m.count, 12)
        XCTAssertEqual(m.last?.pages, 7)
        XCTAssertTrue(zip(m, m.dropFirst()).allSatisfy { ($0.year, $0.month) < ($1.year, $1.month) })
        XCTAssertEqual(m.reduce(0) { $0 + $1.pages }, 10)
    }

    func testMinutesPerBookSorted() {
        let other = UUID()
        let entries = [entry(0, minutes: 10), entry(1, minutes: 50, book: other), entry(2, minutes: 15)]
        let r = Retrospective.minutesPerBook(entries: entries, period: .allTime, today: today)
        XCTAssertEqual(r.map(\.bookID), [other, book])
        XCTAssertEqual(r.map(\.minutes), [50, 25])
    }

    func testTotalsByDay() {
        let t = Totals.byDay([entry(0, pages: 10, minutes: 20), entry(0, pages: 5, minutes: 5)])
        XCTAssertEqual(t[today]?.minutes, 25)
        XCTAssertEqual(t[today]?.pages, 15)
    }

    // MARK: Incentivo

    func testNudge() {
        XCTAssertEqual(Nudge.make(hasBooks: false, minutesToday: 0, goal: 20, streak: 3, hour: 9), .noBooks)
        XCTAssertEqual(Nudge.make(hasBooks: true, minutesToday: 20, goal: 20, streak: 3, hour: 9), .goalReached)
        XCTAssertEqual(Nudge.make(hasBooks: true, minutesToday: 12, goal: 20, streak: 3, hour: 9), .minutesLeft(8))
        XCTAssertEqual(Nudge.make(hasBooks: true, minutesToday: 0, goal: 20, streak: 4, hour: 19), .streakAtRisk(days: 4))
        XCTAssertEqual(Nudge.make(hasBooks: true, minutesToday: 0, goal: 20, streak: 0, hour: 19), .evening)
        XCTAssertEqual(Nudge.make(hasBooks: true, minutesToday: 0, goal: 20, streak: 0, hour: 8), .morning)
        XCTAssertEqual(Nudge.make(hasBooks: true, minutesToday: 0, goal: 20, streak: 0, hour: 14), .afternoon)
    }
}
