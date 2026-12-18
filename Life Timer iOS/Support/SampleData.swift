#if DEBUG
import Foundation
import SwiftData

/// The entries of the old FileMaker list, translated to English, for previews and for screenshots in the simulator.
///
/// Launch with the argument `-SeedSampleData` to start the app with these in an in-memory store;
/// the real store is not touched.
enum SampleData {
    static let launchArgument = "-SeedSampleData"

    private static let entries: [(title: String, timestamp: String)] = [
        ("👀", "2025-10-04T10:18:13+02:00"),
        ("Dishwasher cleaner", "2026-12-13T08:42:31+01:00"),
        ("Dishwasher freshener", "2026-12-13T08:42:33+01:00"),
        ("Range hood filter washed", "2026-11-15T11:28:02+01:00"),
        ("Range hood carbon filter replaced", "2025-09-30T15:00:27+02:00"),
        ("🌋", "2026-12-06T10:15:25+01:00"),
        ("🌋 small", "2021-01-18T06:29:58+01:00"),
    ]

    static func makeContainer() -> ModelContainer {
        do {
            let container = try ModelContainer(
                for: TimerItem.self,
                configurations: ModelConfiguration(isStoredInMemoryOnly: true)
            )
            for (offset, entry) in entries.enumerated() {
                let timestamp = try Date(entry.timestamp, strategy: .iso8601)
                container.mainContext.insert(
                    TimerItem(title: entry.title, timestamp: timestamp, sortIndex: Double(offset + 1))
                )
            }
            return container
        } catch {
            fatalError("Could not create the sample data container: \(error)")
        }
    }
}
#endif
