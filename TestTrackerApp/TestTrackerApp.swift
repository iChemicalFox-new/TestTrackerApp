import SwiftUI
import SwiftData

@main
struct TestTrackerApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            TrackerEntity.self,
            TrackerStateEntity.self
        ])

        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )

        do {
            return try ModelContainer(
                for: schema,
                configurations: [configuration]
            )
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(sharedModelContainer)
    }
}
