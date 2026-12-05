import XCTest

// The app on the simulator, against the real server. CI starts it on port 4000; on a computer
// where 4000 is taken, pass another URL: TEST_RUNNER_API_URL=http://localhost:4200/graphql.
final class OrderUITests: XCTestCase {
    @MainActor
    func testOrdersALatteFromTheRealServer() {
        let app = XCUIApplication()
        if let url = ProcessInfo.processInfo.environment["API_URL"] {
            app.launchEnvironment["API_URL"] = url
        }
        app.launch()

        XCTAssertTrue(app.staticTexts["Latte"].waitForExistence(timeout: 10))
        app.buttons["Add Latte"].tap()
        XCTAssertTrue(app.staticTexts["About 6,600 riel with tax"].waitForExistence(timeout: 5)) // from shared/, formatted for the language
        app.buttons["Order 1"].tap()

        let ready = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'ready in'")).firstMatch
        XCTAssertTrue(ready.waitForExistence(timeout: 10))

        // Kept in the test results (the .xcresult bundle), which CI uploads.
        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Ordered"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }
}
