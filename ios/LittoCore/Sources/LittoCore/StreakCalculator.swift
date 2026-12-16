import Foundation

/// Sequência de dias lendo. Um dia conta se tiver ao menos um registro.
public enum StreakCalculator {
    /// Dias seguidos até hoje. Se hoje ainda não tem registro, a sequência continua viva
    /// a partir de ontem (o dia de hoje ainda está aberto).
    public static func current(days: Set<Day>, today: Day) -> Int {
        var day = days.contains(today) ? today : today.adding(days: -1)
        var count = 0
        while days.contains(day), count < 3_660 {
            count += 1
            day = day.adding(days: -1)
        }
        return count
    }

    /// Maior sequência de todos os tempos.
    public static func best(days: Set<Day>) -> Int {
        var best = 0, run = 0
        var previous: Day?
        for day in days.sorted() {
            if let p = previous, p.days(until: day) == 1 { run += 1 } else { run = 1 }
            best = max(best, run)
            previous = day
        }
        return best
    }
}
