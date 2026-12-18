import SwiftUI

/// Manual sort order based on `Double` sort indexes.
///
/// A moved row gets a value between its new neighbours, so a move changes only the moved rows,
/// which keeps CloudKit sync traffic small.
nonisolated enum SortOrder {
    /// Below this gap between neighbours, all rows are renumbered instead.
    static let minimumGap = 1e-9

    /// New sort indexes after moving the rows at `source` to `destination`, with the semantics of
    /// `Array.move(fromOffsets:toOffset:)`.
    ///
    /// - Parameter indexes: The current sort indexes, in list order.
    /// - Returns: The changed sort indexes, keyed by each row's position before the move.
    ///   Normally only moved rows change. If there is no room between the neighbours (equal values,
    ///   for example after two devices added a timer at the same time), all rows renumber 1, 2, 3…
    static func indexesAfterMove(_ indexes: [Double], from source: IndexSet, to destination: Int) -> [Int: Double] {
        var order = Array(indexes.indices)
        order.move(fromOffsets: source, toOffset: destination)

        // `move` keeps the moved rows together, so their new positions are contiguous.
        let movedPositions = order.indices.filter { source.contains(order[$0]) }
        guard let first = movedPositions.first, let last = movedPositions.last else { return [:] }
        let count = movedPositions.count
        let before = first > order.startIndex ? indexes[order[first - 1]] : nil
        let after = last < order.endIndex - 1 ? indexes[order[last + 1]] : nil

        let newValues: [Double]
        switch (before, after) {
        case let (before?, after?):
            let step = (after - before) / Double(count + 1)
            guard step >= minimumGap else { return renumbered(order: order, indexes: indexes) }
            newValues = (1...count).map { before + step * Double($0) }
        case let (before?, nil):
            newValues = (1...count).map { before + Double($0) }
        case let (nil, after?):
            newValues = (1...count).map { after - Double(count + 1 - $0) }
        case (nil, nil):
            return [:]  // Every row moved, so the order is unchanged.
        }

        var changes: [Int: Double] = [:]
        for (offset, position) in movedPositions.enumerated() where indexes[order[position]] != newValues[offset] {
            changes[order[position]] = newValues[offset]
        }
        return changes
    }

    private static func renumbered(order: [Int], indexes: [Double]) -> [Int: Double] {
        var changes: [Int: Double] = [:]
        for (position, original) in order.enumerated() {
            let value = Double(position + 1)
            if indexes[original] != value {
                changes[original] = value
            }
        }
        return changes
    }
}
