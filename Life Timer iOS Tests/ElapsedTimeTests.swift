import Foundation
import Testing
@testable import LifeTimer

struct ElapsedTimeTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }()

    private func date(_ iso8601: String) throws -> Date {
        try Date(iso8601, strategy: .iso8601)
    }

    private func span(_ start: String, _ end: String) throws -> ElapsedTime {
        ElapsedTime(from: try date(start), to: try date(end), calendar: calendar)
    }

    // MARK: Spans

    @Test func belowOneMinuteIsNow() throws {
        #expect(try span("2026-12-18T10:00:00+01:00", "2026-12-18T10:00:59+01:00").span == .now)
    }

    @Test func minutes() throws {
        #expect(try span("2026-12-18T10:00:00+01:00", "2026-12-18T10:01:00+01:00").span == .minutes(1))
        #expect(try span("2026-12-18T10:00:00+01:00", "2026-12-18T10:59:59+01:00").span == .minutes(59))
    }

    @Test func hours() throws {
        #expect(try span("2026-12-18T10:00:00+01:00", "2026-12-18T11:00:00+01:00").span == .hours(1))
        #expect(try span("2026-12-17T10:00:00+01:00", "2026-12-18T09:59:59+01:00").span == .hours(23))
    }

    @Test func days() throws {
        #expect(try span("2026-12-17T10:00:00+01:00", "2026-12-18T10:00:00+01:00").span == .days(1))
        // Values from the FileMaker list, read on 18.12.2026 at 10:14.
        #expect(try span("2026-12-13T08:42:31+01:00", "2026-12-18T10:14:00+01:00").span == .days(5))
        #expect(try span("2026-12-06T10:15:25+01:00", "2026-12-18T10:14:00+01:00").span == .days(12))
        #expect(try span("2026-11-15T11:28:02+01:00", "2026-12-18T10:14:00+01:00").span == .days(33))
    }

    @Test func daysCountCalendarDatesOnceADayHasPassed() throws {
        // 47 hours, but across two midnights.
        #expect(try span("2026-12-16T23:00:00+01:00", "2026-12-18T22:00:00+01:00").span == .days(2))
        // 25 hours across one midnight.
        #expect(try span("2026-12-17T08:00:00+01:00", "2026-12-18T09:00:00+01:00").span == .days(1))
        // Across a midnight, but less than a day: still hours.
        #expect(try span("2026-12-17T22:00:00+01:00", "2026-12-18T08:00:00+01:00").span == .hours(10))
    }

    @Test func daylightSavingSwitchCountsCalendarDays() throws {
        // Clocks go forward on 29 March 2026 in Berlin, so this span is only 47 hours long.
        #expect(try span("2026-03-28T12:00:00+01:00", "2026-03-30T12:00:00+02:00").span == .days(2))
    }

    @Test func yearsAreCalendarYears() throws {
        // 2024 is a leap year: 366 days make one year, 365 days do not.
        #expect(try span("2023-12-18T12:00:00+01:00", "2024-12-18T12:00:00+01:00").span == .years(1, days: 0))
        #expect(try span("2023-12-18T12:00:00+01:00", "2024-12-17T12:00:00+01:00").span == .days(365))
    }

    @Test func yearsWithRemainingDays() throws {
        // FileMaker showed 2160 and 440 days for these.
        #expect(try span("2021-01-18T06:29:58+01:00", "2026-12-18T10:14:00+01:00").span == .years(5, days: 334))
        #expect(try span("2025-10-04T10:18:13+02:00", "2026-12-18T10:14:00+01:00").span == .years(1, days: 75))
    }

    @Test func futureTimestamp() throws {
        let elapsed = try span("2026-12-21T12:00:00+01:00", "2026-12-18T12:00:00+01:00")
        #expect(elapsed == ElapsedTime(span: .days(3), isFuture: true))
    }

    @Test func justResetIsNowNotFuture() throws {
        // After a reset, the list's clock can lag the new timestamp by a few seconds.
        let elapsed = try span("2026-12-18T10:00:05+01:00", "2026-12-18T10:00:00+01:00")
        #expect(elapsed == ElapsedTime(span: .now))
        #expect(!elapsed.isFuture)
    }

    // MARK: Display

    private func bundle(_ language: String) throws -> Bundle {
        let path = try #require(Bundle.main.path(forResource: language, ofType: "lproj"))
        return try #require(Bundle(path: path))
    }

    private func display(_ span: ElapsedTime.Span, future: Bool = false, _ language: String) throws -> [String] {
        let display = ElapsedTime(span: span, isFuture: future).display(bundle: try bundle(language))
        return [display.value, display.unit]
    }

    @Test func englishDisplay() throws {
        #expect(try display(.now, "en") == ["now", ""])
        #expect(try display(.minutes(12), "en") == ["12", "min"])
        #expect(try display(.hours(3), "en") == ["3", "h"])
        #expect(try display(.days(1), "en") == ["1", "day"])
        #expect(try display(.days(5), "en") == ["5", "days"])
        #expect(try display(.days(2160), "en") == ["2160", "days"])
        #expect(try display(.years(1, days: 0), "en") == ["1", "year"])
        #expect(try display(.years(2, days: 0), "en") == ["2", "years"])
        #expect(try display(.years(1, days: 80), "en") == ["1 y 80", "days"])
        #expect(try display(.years(5, days: 1), "en") == ["5 y 1", "day"])
        #expect(try display(.days(3), future: true, "en") == ["in 3", "days"])
        #expect(try display(.years(2, days: 0), future: true, "en") == ["in 2", "years"])
    }

    @Test func germanDisplay() throws {
        #expect(try display(.now, "de") == ["jetzt", ""])
        #expect(try display(.minutes(12), "de") == ["12", "Min."])
        #expect(try display(.hours(3), "de") == ["3", "Std."])
        #expect(try display(.days(1), "de") == ["1", "Tag"])
        #expect(try display(.days(5), "de") == ["5", "Tage"])
        #expect(try display(.years(1, days: 0), "de") == ["1", "Jahr"])
        #expect(try display(.years(2, days: 0), "de") == ["2", "Jahre"])
        #expect(try display(.years(1, days: 80), "de") == ["1 J. 80", "Tage"])
        #expect(try display(.days(1), future: true, "de") == ["in 1", "Tag"])
        #expect(try display(.days(3), future: true, "de") == ["in 3", "Tagen"])
        #expect(try display(.years(2, days: 0), future: true, "de") == ["in 2", "Jahren"])
    }
}
