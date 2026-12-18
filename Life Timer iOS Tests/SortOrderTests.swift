import Foundation
import Testing
@testable import LifeTimer

struct SortOrderTests {
    /// Applies a move to labelled rows and returns the labels sorted by their new indexes.
    private func order(
        _ rows: [(label: String, index: Double)],
        from source: IndexSet,
        to destination: Int
    ) -> (labels: [String], changed: Int) {
        let changes = SortOrder.indexesAfterMove(rows.map(\.index), from: source, to: destination)
        var updated = rows
        for (position, index) in changes {
            updated[position].index = index
        }
        let labels = updated.enumerated()
            .sorted { ($0.element.index, $0.offset) < ($1.element.index, $1.offset) }
            .map(\.element.label)
        return (labels, changes.count)
    }

    private let abc: [(label: String, index: Double)] = [("a", 1), ("b", 2), ("c", 3)]

    @Test func moveToFront() {
        let result = order(abc, from: [2], to: 0)
        #expect(result.labels == ["c", "a", "b"])
        #expect(result.changed == 1)
    }

    @Test func moveToEnd() {
        let result = order(abc, from: [0], to: 3)
        #expect(result.labels == ["b", "c", "a"])
        #expect(result.changed == 1)
    }

    @Test func moveIntoTheMiddle() {
        let result = order(abc, from: [0], to: 2)
        #expect(result.labels == ["b", "a", "c"])
        #expect(result.changed == 1)
    }

    @Test func moveSeveralRows() {
        let rows: [(label: String, index: Double)] = [("a", 1), ("b", 2), ("c", 3), ("d", 4)]
        let result = order(rows, from: [0, 2], to: 4)
        #expect(result.labels == ["b", "d", "a", "c"])
        #expect(result.changed == 2)
    }

    @Test func moveOntoItselfChangesNothing() {
        #expect(SortOrder.indexesAfterMove([1, 2, 3], from: [1], to: 1).isEmpty)
        #expect(SortOrder.indexesAfterMove([1, 2, 3], from: [1], to: 2).isEmpty)
    }

    @Test func equalNeighboursRenumberEverything() {
        let rows: [(label: String, index: Double)] = [("a", 1), ("b", 1), ("c", 1)]
        let result = order(rows, from: [2], to: 1)
        #expect(result.labels == ["a", "c", "b"])
    }

    @Test func exhaustedGapRenumbers() {
        let rows: [(label: String, index: Double)] = [("a", 1), ("b", 1 + 1e-10), ("c", 3)]
        let result = order(rows, from: [2], to: 1)
        #expect(result.labels == ["a", "c", "b"])
        #expect(SortOrder.indexesAfterMove(rows.map(\.index), from: [2], to: 1) == [1: 3, 2: 2])
    }

    @Test func manyMovesBetweenTheSameNeighboursStayOrdered() {
        var rows: [(label: String, index: Double)] = [("a", 1), ("b", 2), ("c", 3)]
        // Repeatedly move the last row between the first two, halving the gap each time.
        for _ in 0..<100 {
            let changes = SortOrder.indexesAfterMove(rows.map(\.index), from: [2], to: 1)
            for (position, index) in changes {
                rows[position].index = index
            }
            rows.sort { $0.index < $1.index }
            #expect(Set(rows.map(\.index)).count == 3)
        }
    }
}
