import SwiftUI
import SwiftData

@main
struct seeditApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Pot.self,
            Transaction.self,
            AppSettings.self,
            InterestTier.self,
            Tag.self,
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        if let container = try? ModelContainer(for: schema, configurations: [configuration]) {
            return container
        }

        wipeDefaultStore()

        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Could not create ModelContainer after wiping store: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(sharedModelContainer)
    }

    private static func wipeDefaultStore() {
        let fileManager = FileManager.default
        guard let appSupport = try? fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: false
        ) else { return }

        let candidates = ["default.store", "default.store-shm", "default.store-wal"]
        for name in candidates {
            let url = appSupport.appendingPathComponent(name)
            try? fileManager.removeItem(at: url)
        }
    }
}
