import SwiftUI
import SwiftData

@main
struct LittoApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(for: [Book.self, ReadingLog.self])
    }
}
