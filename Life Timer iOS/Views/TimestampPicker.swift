import SwiftUI

/// Popover content for changing a timer's timestamp.
///
/// Changes apply immediately. `DatePicker` has no seconds: changing the date or time drops them,
/// leaving the picker untouched keeps the original seconds, "Now" sets the exact current time.
struct TimestampPicker: View {
    @Binding var timestamp: Date
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 8) {
            DatePicker("Timestamp", selection: $timestamp, displayedComponents: [.date, .hourAndMinute])
                .datePickerStyle(.graphical)
                .labelsHidden()
            HStack {
                Button("Now") {
                    timestamp = .now
                }
                Spacer()
                Button("Done") {
                    dismiss()
                }
                .fontWeight(.semibold)
            }
        }
        .padding()
        .frame(minWidth: 320)
        .tint(Color(uiColor: .appTint))
    }
}
