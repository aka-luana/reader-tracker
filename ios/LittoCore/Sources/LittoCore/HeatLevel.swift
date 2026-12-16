import Foundation

/// Intensidade de um dia no mapa de calor (0 = sem leitura, 4 = muito acima da meta).
public enum HeatLevel: Int, Sendable {
    case none = 0, low, medium, high, veryHigh

    public init(minutes: Int, pages: Int, goal: Int, hasEntry: Bool) {
        guard hasEntry else { self = .none; return }
        let g = Double(max(goal, 1))
        if Double(minutes) >= g * 1.5 { self = .veryHigh }
        else if Double(minutes) >= g { self = .high }
        else if Double(minutes) >= g / 2 || pages >= 10 { self = .medium }
        else { self = .low }
    }
}
