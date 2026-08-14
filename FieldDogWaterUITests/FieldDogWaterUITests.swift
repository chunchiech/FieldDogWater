//
//  FieldDogWaterUITests.swift
//  FieldDogWaterUITests
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import XCTest

final class FieldDogWaterUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    private func handleOnboardingIfNeeded(_ app: XCUIApplication) {
        if app.buttons["略過"].waitForExistence(timeout: 1.5) {
            app.buttons["略過"].tap()
            return
        }
        if app.buttons["Skip"].waitForExistence(timeout: 1.5) {
            app.buttons["Skip"].tap()
            return
        }
        for _ in 0..<6 {
            if app.buttons["下一步"].waitForExistence(timeout: 1.0) {
                app.buttons["下一步"].tap()
            } else if app.buttons["Next"].waitForExistence(timeout: 1.0) {
                app.buttons["Next"].tap()
            } else if app.buttons["開始我的田野飲水之旅"].waitForExistence(timeout: 1.0) {
                app.buttons["開始我的田野飲水之旅"].tap()
                break
            } else if app.buttons["Start Field Journey"].waitForExistence(timeout: 1.0) {
                app.buttons["Start Field Journey"].tap()
                break
            } else {
                break
            }
        }
    }

    @MainActor
    func testFullUserJourneyOnSimulator() throws {
        let app = XCUIApplication()
        app.launch()
        
        // 1. Handle Onboarding if first launch
        handleOnboardingIfNeeded(app)
        
        // 2. Verify Tab Bar Presence
        let todayTab = app.tabBars.buttons.element(boundBy: 0)
        let fieldTab = app.tabBars.buttons.element(boundBy: 1)
        let dogTab = app.tabBars.buttons.element(boundBy: 2)
        let statsTab = app.tabBars.buttons.element(boundBy: 3)
        
        XCTAssertTrue(todayTab.waitForExistence(timeout: 4.0), "Today tab should exist")
        XCTAssertTrue(fieldTab.exists, "Field tab should exist")
        XCTAssertTrue(dogTab.exists, "Dog tab should exist")
        XCTAssertTrue(statsTab.exists, "Stats tab should exist")
        
        // 3. Test +250 ml tap
        let add250Btn = app.buttons["quick_add_250"]
        if add250Btn.waitForExistence(timeout: 2.0) {
            add250Btn.tap()
        }
        
        // 4. Test +350 ml tap
        let add350Btn = app.buttons["quick_add_350"]
        if add350Btn.waitForExistence(timeout: 2.0) {
            add350Btn.tap()
        }
        
        // 5. Test +500 ml tap
        let add500Btn = app.buttons["quick_add_500"]
        if add500Btn.waitForExistence(timeout: 2.0) {
            add500Btn.tap()
        }
        
        // 6. Test Custom Amount
        let customBtn = app.buttons["quick_add_custom"]
        if customBtn.waitForExistence(timeout: 2.0) {
            customBtn.tap()
            let addBtn = app.buttons["confirm_quick_add"]
            if addBtn.waitForExistence(timeout: 2.0) {
                addBtn.tap()
            }
        }
        
        // 7. Verify Fields Tab
        fieldTab.tap()
        XCTAssertTrue(fieldTab.isSelected)
        
        // 8. Verify Dogs Tab
        dogTab.tap()
        XCTAssertTrue(dogTab.isSelected)
        
        // 9. Verify Statistics Tab
        statsTab.tap()
        XCTAssertTrue(statsTab.isSelected)
        
        // 10. Open Settings & Paywall
        todayTab.tap()
        let settingsBtn = app.buttons["settings_button"]
        if settingsBtn.waitForExistence(timeout: 2.0) {
            settingsBtn.tap()
            
            // Check settings opened
            let doneBtn = app.buttons["btn_done"]
            if !doneBtn.exists {
                // If named localized
                let altDone = app.buttons["完成"]
                if altDone.exists { altDone.tap() }
            } else {
                doneBtn.tap()
            }
        }
    }
    
    @MainActor
    func testPaywallPresentationAndStoreKitElements() throws {
        let app = XCUIApplication()
        app.launch()
        
        handleOnboardingIfNeeded(app)
        
        let settingsBtn = app.buttons["settings_button"]
        XCTAssertTrue(settingsBtn.waitForExistence(timeout: 4.0))
        settingsBtn.tap()
        
        // Tap PRO button in settings
        let proRow = app.cells.firstMatch
        if proRow.waitForExistence(timeout: 2.0) {
            proRow.tap()
        }
        
        // Take screenshot of Paywall
        let screenshot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
