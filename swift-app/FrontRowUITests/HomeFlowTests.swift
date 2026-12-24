import XCTest

/// Walks through Home the way a person would, and keeps a screenshot of each
/// step in the test results.
final class HomeFlowTests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testBrowseEvents() {
        let app = XCUIApplication()
        app.launch()

        let first = app.buttons["ticket-lakers"]
        XCTAssertTrue(first.waitForExistence(timeout: 20))
        keepScreenshot("1-home")

        // Card opens its page, and the system back swipe returns.
        first.tap()
        let title = app.staticTexts["Lakers vs Celtics"]
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        keepScreenshot("2-event")
        let edge = app.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0.5))
        edge.press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.95, dy: 0.5)))
        XCTAssertTrue(app.buttons["View all"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["View all"].isHittable)

        app.buttons["View all"].tap()
        XCTAssertTrue(app.staticTexts["3 Upcoming Events"].waitForExistence(timeout: 5))
        keepScreenshot("3-upcoming")
        app.navigationBars.buttons.firstMatch.tap()

        app.buttons["filter-type"].tap()
        let theater = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Theater'")).firstMatch
        XCTAssertTrue(theater.waitForExistence(timeout: 5))
        keepScreenshot("4-type-menu")
        theater.tap()
        XCTAssertTrue(app.buttons["Clear"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["ticket-lakers"].exists)
        keepScreenshot("5-filtered")
        app.buttons["Clear"].tap()

        app.swipeUp()
        keepScreenshot("6-scrolled")
    }

    @MainActor
    func testNoUpcomingEvents() {
        let app = XCUIApplication()
        app.launchArguments = ["-noUpcomingEvents"]
        app.launch()
        XCTAssertTrue(app.staticTexts["No upcoming events"].waitForExistence(timeout: 20))
        keepScreenshot("7-no-upcoming")
        app.buttons["Add"].tap()
        XCTAssertTrue(app.staticTexts["Add an event"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testGuestProfile() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.buttons["Profile"].waitForExistence(timeout: 20))
        app.buttons["Profile"].tap()
        XCTAssertTrue(app.buttons["Create account"].waitForExistence(timeout: 5))
        keepScreenshot("8-profile-guest")
        app.buttons["Events"].tap()
        XCTAssertTrue(app.buttons["ticket-lakers"].isHittable)
        app.buttons["Add event"].tap()
        XCTAssertTrue(app.staticTexts["Add an event"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testSignedInProfile() {
        let app = XCUIApplication()
        app.launchArguments = ["-signedIn"]
        app.launch()
        XCTAssertTrue(app.buttons["Profile"].waitForExistence(timeout: 20))
        app.buttons["Profile"].tap()
        XCTAssertTrue(app.buttons["Sign out"].waitForExistence(timeout: 5))
        keepScreenshot("9-profile-signed-in")
    }

    @MainActor
    private func keepScreenshot(_ name: String) {
        // Let the transition finish so the picture shows the settled screen.
        Thread.sleep(forTimeInterval: 1)
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
