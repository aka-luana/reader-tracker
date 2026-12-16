import SwiftUI
import SwiftData
import LittoCore

/// Esqueleto do app: três abas que serão preenchidas nas próximas etapas.
struct RootView: View {
    var body: some View {
        TabView {
            TodayPlaceholder()
                .tabItem { Label("Hoje", systemImage: "book") }
            Text("Livros")
                .tabItem { Label("Livros", systemImage: "books.vertical") }
            Text("Retrospectiva")
                .tabItem { Label("Retrospectiva", systemImage: "chart.bar") }
        }
    }
}

/// Prova de que o app lê o banco e usa as regras do LittoCore.
private struct TodayPlaceholder: View {
    @Query private var logs: [ReadingLog]

    private var streak: Int {
        let days = Set(logs.compactMap { $0.entry?.day })
        return StreakCalculator.current(days: days, today: Day(.now))
    }

    var body: some View {
        VStack(spacing: 8) {
            Text("Litto").font(.largeTitle.bold())
            Text("Sequência: \(streak) dias")
        }
    }
}

#Preview { RootView().modelContainer(for: [Book.self, ReadingLog.self], inMemory: true) }
