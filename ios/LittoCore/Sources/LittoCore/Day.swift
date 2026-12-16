import Foundation

/// Um dia do calendário, guardado como número (dias desde 1970).
/// Somar e subtrair dias vira conta de inteiros, sem se preocupar com fuso e horário de verão.
public struct Day: Hashable, Comparable, Sendable {
    public let ordinal: Int

    public init(ordinal: Int) { self.ordinal = ordinal }

    public init(_ date: Date, calendar: Calendar = .current) {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(identifier: "UTC")!
        let normalized = utc.date(from: DateComponents(year: c.year, month: c.month, day: c.day))!
        self.ordinal = Int((normalized.timeIntervalSince1970 / 86_400).rounded())
    }

    public static func < (a: Day, b: Day) -> Bool { a.ordinal < b.ordinal }

    public func adding(days: Int) -> Day { Day(ordinal: ordinal + days) }
    public func days(until other: Day) -> Int { other.ordinal - ordinal }

    /// Componentes (ano, mês, dia, dia da semana 1 = domingo) no calendário gregoriano.
    public var components: (year: Int, month: Int, day: Int, weekday: Int) {
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(identifier: "UTC")!
        let date = Date(timeIntervalSince1970: Double(ordinal) * 86_400)
        let c = utc.dateComponents([.year, .month, .day, .weekday], from: date)
        return (c.year!, c.month!, c.day!, c.weekday!)
    }

    /// Meia-noite deste dia no calendário informado (para mostrar datas na tela).
    public func date(calendar: Calendar = .current) -> Date {
        let c = components
        return calendar.date(from: DateComponents(year: c.year, month: c.month, day: c.day))!
    }
}
