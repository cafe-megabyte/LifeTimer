import XCTest

/// End-to-end checks of the interactions that need real keyboard input.
///
/// The app starts with the sample data in an in-memory store, in English.
final class LifeTimerUITests: XCTestCase {
    private var app: XCUIApplication!

    @MainActor
    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-SeedSampleData", "-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        app.launch()
    }

    @MainActor
    func testAddTimerAndTypeTitle() {
        app.buttons["Add Timer"].tap()

        // The new timer's title is focused right away, so typing goes straight into it.
        let focused = app.descendants(matching: .any)
            .matching(NSPredicate(format: "hasKeyboardFocus == true"))
            .firstMatch
        XCTAssertTrue(focused.waitForExistence(timeout: 2))
        focused.typeText("Coffee machine descaled\n")

        // Return ends editing instead of adding a line break.
        XCTAssertTrue(app.keyboards.firstMatch.waitForNonExistence(timeout: 2))
        let title = app.descendants(matching: .any)
            .matching(NSPredicate(format: "value == %@", "Coffee machine descaled"))
            .firstMatch
        XCTAssertTrue(title.exists)
    }

    @MainActor
    func testResetTimer() {
        // The first sample timer is more than a year old.
        let elapsed = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'year'")).firstMatch
        XCTAssertTrue(elapsed.waitForExistence(timeout: 2))
        XCTAssertEqual(app.buttons.matching(NSPredicate(format: "label == 'now'")).count, 0)

        elapsed.tap()
        let reset = app.buttons["Reset Timer"]
        XCTAssertTrue(reset.waitForExistence(timeout: 2))
        reset.tap()

        let now = app.buttons.matching(NSPredicate(format: "label == 'now'")).firstMatch
        XCTAssertTrue(now.waitForExistence(timeout: 2))
    }

    @MainActor
    func testCancelResetKeepsTimestamp() {
        let elapsed = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'year'")).firstMatch
        XCTAssertTrue(elapsed.waitForExistence(timeout: 2))
        let label = elapsed.label

        elapsed.tap()
        XCTAssertTrue(app.buttons["Reset Timer"].waitForExistence(timeout: 2))
        // Tapping outside the dialog dismisses it without resetting. The top left corner is outside the action
        // sheet on narrow screens and outside the popover the dialog becomes on wide ones (iPhone Duo).
        app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.05, dy: 0.08)).tap()

        XCTAssertTrue(app.buttons["Reset Timer"].waitForNonExistence(timeout: 2))
        XCTAssertTrue(app.buttons[label].exists)
    }
}
