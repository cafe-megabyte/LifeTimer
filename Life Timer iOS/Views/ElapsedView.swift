import SwiftUI

/// The elapsed time since `since`: a large value with its unit below, or beside it at
/// accessibility text sizes, where the block sits below the title instead of next to it.
struct ElapsedView: View {
    let since: Date
    let now: Date

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let elapsed = ElapsedTime(from: since, to: now)
        let display = elapsed.display()
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 6))
            : AnyLayout(VStackLayout(alignment: .trailing, spacing: 0))
        layout {
            Text(display.value)
                .font(.title3.weight(.semibold))
                .monospacedDigit()
            if !display.unit.isEmpty {
                Text(display.unit)
                    .font(.caption)
            }
        }
        .multilineTextAlignment(dynamicTypeSize.isAccessibilitySize ? .leading : .trailing)
        .foregroundStyle(.tint)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText(for: elapsed, display: display))
        .accessibilityHint(Text("Double-tap to reset the timer."))
    }

    /// Spoken form with full unit names, e.g. "1 year, 75 days" or "in 3 days".
    private func accessibilityText(for elapsed: ElapsedTime, display: ElapsedTime.Display) -> String {
        let fields: Set<Date.ComponentsFormatStyle.Field>
        switch elapsed.span {
        case .now:
            return display.value
        case .minutes:
            fields = [.minute]
        case .hours:
            fields = [.hour]
        case .days:
            fields = [.day]
        case .years:
            fields = [.year, .day]
        }
        if elapsed.isFuture {
            return since.formatted(.relative(presentation: .numeric, unitsStyle: .wide))
        }
        return (since..<now).formatted(.components(style: .wide, fields: fields))
    }
}
