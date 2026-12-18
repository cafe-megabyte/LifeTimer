import Foundation

/// How long ago a timer's timestamp was, in the single most fitting unit.
///
/// Spans are calendar-based (`Calendar.dateComponents`), so daylight-saving switches and
/// leap years count correctly. See `init(from:to:calendar:)` for how days are counted.
nonisolated struct ElapsedTime: Equatable, Sendable {
    enum Span: Equatable, Sendable {
        /// Less than a minute.
        case now
        case minutes(Int)
        case hours(Int)
        case days(Int)
        /// At least one year: whole years plus the remaining days.
        case years(Int, days: Int)
    }

    let span: Span
    /// Whether the timestamp lies in the future. Never true for `.now`.
    let isFuture: Bool

    init(span: Span, isFuture: Bool = false) {
        self.span = span
        self.isFuture = span == .now ? false : isFuture
    }

    /// Below one day the span is exact (minutes, hours). From one full day on, days and years are
    /// counted by calendar date, ignoring the time of day, like the FileMaker list did:
    /// 15.11. 11:28 → 18.12. 10:14 is 33 days.
    init(from start: Date, to end: Date, calendar: Calendar = .current) {
        let isFuture = start > end
        let (earlier, later) = isFuture ? (end, start) : (start, end)
        let exact = calendar.dateComponents([.day, .hour, .minute], from: earlier, to: later)

        let span: Span
        if let fullDays = exact.day, fullDays > 0 {
            let dates = calendar.dateComponents(
                [.year, .day],
                from: calendar.startOfDay(for: earlier),
                to: calendar.startOfDay(for: later)
            )
            let years = dates.year ?? 0
            let days = dates.day ?? 0
            span = years > 0 ? .years(years, days: days) : .days(days)
        } else if let hours = exact.hour, hours > 0 {
            span = .hours(hours)
        } else if let minutes = exact.minute, minutes > 0 {
            span = .minutes(minutes)
        } else {
            span = .now
        }
        self.init(span: span, isFuture: isFuture)
    }
}

// MARK: - Display

nonisolated extension ElapsedTime {
    /// The two lines shown in a row: a large value and a small unit below it.
    struct Display: Equatable, Sendable {
        let value: String
        /// Empty for `.now`.
        let unit: String
    }

    /// Localized display text. Tests pass a language's `.lproj` bundle; the app uses the main bundle.
    func display(bundle: Bundle = .main) -> Display {
        let value: String
        let unit: String
        switch span {
        case .now:
            return Display(value: String(localized: "now", bundle: bundle, comment: "Elapsed time below one minute."), unit: "")
        case .minutes(let minutes):
            value = String(minutes)
            unit = String(localized: "min", bundle: bundle, comment: "Abbreviated unit below a number of minutes.")
        case .hours(let hours):
            value = String(hours)
            unit = String(localized: "h", bundle: bundle, comment: "Abbreviated unit below a number of hours.")
        case .days(let days):
            value = String(days)
            unit = dayUnit(days, bundle: bundle)
        case .years(let years, days: 0):
            value = String(years)
            unit = yearUnit(years, bundle: bundle)
        case .years(let years, let days):
            value = String(
                localized: "\(years) y \(days)",
                bundle: bundle,
                comment: "Elapsed years and days, e.g. “1 y 80”; the unit “days” is shown below."
            )
            unit = dayUnit(days, bundle: bundle)
        }
        guard isFuture else { return Display(value: value, unit: unit) }
        return Display(
            value: String(localized: "in \(value)", bundle: bundle, comment: "Prefix for a timestamp in the future, e.g. “in 3”."),
            unit: unit
        )
    }

    // String Catalog plurals must contain the number, which is shown separately here, so singular
    // and plural units are separate strings. German needs the dative after “in” (“in 3 Tagen”),
    // hence the extra future plurals.

    private func dayUnit(_ days: Int, bundle: Bundle) -> String {
        if days == 1 {
            return String(localized: "day", bundle: bundle, comment: "Unit below an elapsed number of 1.")
        }
        return isFuture
            ? String(localized: "days (future)", bundle: bundle, comment: "Unit below a number of days in the future, after “in”.")
            : String(localized: "days", bundle: bundle, comment: "Unit below an elapsed number other than 1.")
    }

    private func yearUnit(_ years: Int, bundle: Bundle) -> String {
        if years == 1 {
            return String(localized: "year", bundle: bundle, comment: "Unit below an elapsed number of 1 year.")
        }
        return isFuture
            ? String(localized: "years (future)", bundle: bundle, comment: "Unit below a number of years in the future, after “in”.")
            : String(localized: "years", bundle: bundle, comment: "Unit below an elapsed number of years other than 1.")
    }
}
