import SwiftData
import SwiftUI

/// One list row with three tap targets: the title (edit inline), the timestamp (date picker)
/// and the elapsed time (reset).
struct TimerRow: View {
    @Bindable var timer: TimerItem
    let now: Date
    var focusedTimer: FocusState<PersistentIdentifier?>.Binding

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var isEditingTimestamp = false
    @State private var isConfirmingReset = false
    @State private var resetCount = 0
    @State private var titleWidth: CGFloat = 0
    /// The title layout when editing began, see `titleField`.
    @State private var titleLayoutWhenEditing = TitleLayout()

    var body: some View {
        // At accessibility text sizes the elapsed time moves below the title.
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(alignment: .center, spacing: 12))
        layout {
            VStack(alignment: .leading, spacing: 2) {
                titleField
                timestampButton
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { titleWidth = $0 }
            .onChange(of: titleLayout, initial: true) { keepTitleLayoutUnlessEditing() }
            .onChange(of: isEditingTitle) { keepTitleLayoutUnlessEditing() }

            resetButton
        }
        .sensoryFeedback(.success, trigger: resetCount)
    }

    // MARK: Title

    private var titleField: some View {
        // A vertical text field keeps a wrapped height when it gets wider (e.g. unfolding an iPhone Duo) or its
        // text gets shorter from outside (e.g. iCloud), so it is rebuilt when either changes. Not while editing,
        // so that the keyboard stays up; the field catches up when editing ends.
        TextField("Untitled", text: $timer.title, axis: .vertical)
            .id(isEditingTitle ? titleLayoutWhenEditing : titleLayout)
            .focused(focusedTimer, equals: timer.persistentModelID)
            .submitLabel(.done)
            .accessibilityLabel(Text("Title"))
            .onChange(of: timer.title) { _, title in
                // A vertical text field turns Return into a line break; treat it as "done" instead.
                guard title.contains(where: \.isNewline) else { return }
                timer.title = title
                    .split(whereSeparator: \.isNewline)
                    .map { $0.trimmingCharacters(in: .whitespaces) }
                    .filter { !$0.isEmpty }
                    .joined(separator: " ")
                focusedTimer.wrappedValue = nil
            }
    }

    private var isEditingTitle: Bool {
        focusedTimer.wrappedValue == timer.persistentModelID
    }

    private struct TitleLayout: Hashable {
        var width: CGFloat = 0
        var title = ""
    }

    private var titleLayout: TitleLayout {
        TitleLayout(width: titleWidth, title: timer.title)
    }

    private func keepTitleLayoutUnlessEditing() {
        if !isEditingTitle {
            titleLayoutWhenEditing = titleLayout
        }
    }

    private var displayTitle: String {
        timer.title.isEmpty ? String(localized: "Untitled") : timer.title
    }

    // MARK: Timestamp

    private var timestampButton: some View {
        Button {
            focusedTimer.wrappedValue = nil
            isEditingTimestamp = true
        } label: {
            Text(timer.timestamp, format: Self.timestampFormat)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .monospacedDigit()
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)  // Wrap at large text sizes, don't truncate.
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(timer.timestamp, format: Self.timestampFormat))
        .accessibilityHint(Text("Double-tap to change the timestamp."))
        .popover(isPresented: $isEditingTimestamp) {
            TimestampPicker(timestamp: $timer.timestamp)
                .presentationCompactAdaptation(.popover)
        }
    }

    /// Numeric date and time with seconds, in the user's locale (e.g. "13.12.2026, 08:42:33").
    private static let timestampFormat = Date.FormatStyle()
        .day(.twoDigits)
        .month(.twoDigits)
        .year()
        .hour()
        .minute()
        .second()

    // MARK: Reset

    private var resetButton: some View {
        Button {
            focusedTimer.wrappedValue = nil
            isConfirmingReset = true
        } label: {
            ElapsedView(since: timer.timestamp, now: now)
        }
        .buttonStyle(.plain)
        .confirmationDialog(
            Text("Reset “\(displayTitle)”?"),
            isPresented: $isConfirmingReset,
            titleVisibility: .visible
        ) {
            Button("Reset Timer", role: .destructive) {
                timer.timestamp = .now
                resetCount += 1
            }
        } message: {
            Text("The timestamp will be set to now.")
        }
    }
}
