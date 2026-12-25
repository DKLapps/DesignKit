import XCTest

final class PressProbeTests: XCTestCase {
    @MainActor func testPress() {
        let app = XCUIApplication()
        app.launchArguments = ["-PressProbe"]
        app.launch()
        sleep(3)
        for index in 0..<5 {
            let button = app.buttons["b\(index)"]
            XCTAssertTrue(button.waitForExistence(timeout: 10))
            // Near the left end of the frame: the padding takes the tap too.
            button.coordinate(withNormalizedOffset: CGVector(dx: 0.06, dy: 0.5)).press(forDuration: 1.5)
            sleep(1)
            print("SNAPSHOT-RESIZED PRESS b\(index) \(button.frame) \(app.staticTexts.allElementsBoundByIndex.map(\.label).filter { $0.hasPrefix("taps") })")
        }
        sleep(1)
    }
}
