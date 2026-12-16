import Foundation

/// A mensagem de incentivo do dia. A tela transforma cada caso em texto.
public enum Nudge: Equatable, Sendable {
    case noBooks
    case goalReached
    case minutesLeft(Int)
    case streakAtRisk(days: Int)
    case morning
    case afternoon
    case evening

    public static func make(hasBooks: Bool, minutesToday: Int, goal: Int, streak: Int, hour: Int) -> Nudge {
        if !hasBooks { return .noBooks }
        if minutesToday >= goal { return .goalReached }
        if minutesToday > 0 { return .minutesLeft(goal - minutesToday) }
        if streak > 0 && hour >= 18 { return .streakAtRisk(days: streak) }
        if hour < 12 { return .morning }
        if hour < 18 { return .afternoon }
        return .evening
    }
}
