import XCTest

final class WishlistFlowTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testCreateAccountAddProductAndNewList() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-resetWishlist"]
        app.launch()

        XCTAssertTrue(app.staticTexts["MY WISHLIST"].waitForExistence(timeout: 5))
        saveScreenshot(named: "01-login")

        type("Riya", into: app.textFields["nameField"], app: app)
        type("riya@example.com", into: app.textFields["emailField"], app: app)
        type("password", into: app.secureTextFields["passwordField"], app: app)
        dismissKeyboard(app)
        app.buttons["authSubmit"].tap()

        XCTAssertTrue(app.buttons["wishlistTab-Riya's Wishlist"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Tap plus and add a product.\nYour wishlist starts here."].exists)
        saveScreenshot(named: "02-empty-board")

        app.buttons["openMenu"].tap()
        app.buttons["Add product"].tap()
        XCTAssertTrue(app.textFields["productNameField"].waitForExistence(timeout: 5))
        type("rhode pocket blush", into: app.textFields["productNameField"], app: app)
        dismissKeyboard(app)
        app.buttons["addProductSubmit"].tap()

        XCTAssertTrue(app.staticTexts["rhode pocket blush"].waitForExistence(timeout: 5) || app.buttons["rhode pocket blush"].waitForExistence(timeout: 2))
        saveScreenshot(named: "03-product")

        app.buttons["openMenu"].tap()
        app.buttons["New wishlist"].tap()
        XCTAssertTrue(app.textFields["wishlistNameField"].waitForExistence(timeout: 5))
        type("Gift list", into: app.textFields["wishlistNameField"], app: app)
        dismissKeyboard(app)
        app.buttons["createWishlistSubmit"].tap()

        XCTAssertTrue(app.buttons["wishlistTab-Gift list"].waitForExistence(timeout: 5))
        saveScreenshot(named: "04-second-list")

        app.buttons["wishlistTab-Riya's Wishlist"].tap()
        XCTAssertTrue(app.staticTexts["rhode pocket blush"].waitForExistence(timeout: 5) || app.buttons["rhode pocket blush"].waitForExistence(timeout: 2))

        app.buttons["signOut"].tap()
        XCTAssertTrue(app.staticTexts["MY WISHLIST"].waitForExistence(timeout: 5))
        saveScreenshot(named: "05-signed-out")
    }

    private func type(_ text: String, into field: XCUIElement, app: XCUIApplication) {
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        if !field.hasFocus {
            dismissKeyboard(app)
            field.tap()
        }
        field.typeText(text)
    }

    private func dismissKeyboard(_ app: XCUIApplication) {
        if app.keyboards.buttons["Return"].exists {
            app.keyboards.buttons["Return"].tap()
        } else if app.keyboards.buttons["Done"].exists {
            app.keyboards.buttons["Done"].tap()
        } else if app.keyboards.element.exists {
            app.swipeDown()
        }
    }

    private func saveScreenshot(named name: String) {
        let screenshot = XCUIScreen.main.screenshot()
        let url = URL(fileURLWithPath: "/tmp/wishlist-\(name).png")
        try? screenshot.pngRepresentation.write(to: url)
    }
}
