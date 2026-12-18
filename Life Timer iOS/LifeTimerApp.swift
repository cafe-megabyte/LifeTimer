import SwiftData
import SwiftUI

@main
struct LifeTimerApp: App {
    private let container: ModelContainer

    init() {
        #if DEBUG
        if CommandLine.arguments.contains(SampleData.launchArgument) {
            container = SampleData.makeContainer()
            return
        }
        #endif
        do {
            // The default configuration uses `cloudKitDatabase: .automatic`: CloudKit once the
            // iCloud entitlement exists, a local store until then.
            container = try ModelContainer(for: TimerItem.self)
        } catch {
            fatalError("Could not create the model container: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            TimerListView()
                .tint(Color(uiColor: .appTint))
        }
        .modelContainer(container)
    }
}
