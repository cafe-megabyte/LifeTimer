import Foundation
import SwiftData

/// One entry in the list: a title and the moment the timer was last (re)started.
///
/// Every attribute has a default value and none is unique, as CloudKit sync requires.
/// Not named `LifeTimer`: a type named like its module breaks qualified names such as `LifeTimer.LifeTimer`.
@Model
final class TimerItem {
    var title: String = ""
    var timestamp: Date = Date.now
    /// Manual sort position; lower values come first.
    var sortIndex: Double = 0
    var createdAt: Date = Date.now

    init(title: String, timestamp: Date = .now, sortIndex: Double) {
        self.title = title
        self.timestamp = timestamp
        self.sortIndex = sortIndex
        self.createdAt = .now
    }
}
