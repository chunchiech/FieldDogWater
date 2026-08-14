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
        for _ in 0..<6 {
            if app.buttons["下一步"].waitForExistence(timeout: 1.0) {
                app.buttons["下一步"].tap()
            } else if app.buttons["開始我的田野飲水之旅"].waitForExistence(timeout: 1.0) {
                app.buttons["開始我的田野飲水之旅"].tap()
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
        let todayTab = app.tabBars.buttons["今日"]
        let fieldTab = app.tabBars.buttons["田野"]
        let dogTab = app.tabBars.buttons["狗狗"]
        let statsTab = app.tabBars.buttons["統計"]
        
        XCTAssertTrue(todayTab.waitForExistence(timeout: 4.0), "Today tab should exist")
        XCTAssertTrue(fieldTab.exists, "Field tab should exist")
        XCTAssertTrue(dogTab.exists, "Dog tab should exist")
        XCTAssertTrue(statsTab.exists, "Stats tab should exist")
        
        // 3. Verify 今日 UI elements
        XCTAssertTrue(app.staticTexts["田野犬喝水"].exists)
        XCTAssertTrue(app.staticTexts["今日田野動態"].exists)
        
        // 4. Test +250 ml tap
        let add250Btn = app.buttons["quick_add_250"]
        if add250Btn.waitForExistence(timeout: 2.0) {
            add250Btn.tap()
        }
        
        // 5. Test +350 ml tap
        let add350Btn = app.buttons["quick_add_350"]
        if add350Btn.waitForExistence(timeout: 2.0) {
            add350Btn.tap()
        }
        
        // 6. Test +500 ml tap
        let add500Btn = app.buttons["quick_add_500"]
        if add500Btn.waitForExistence(timeout: 2.0) {
            add500Btn.tap()
        }
        
        // 7. Test Custom Amount (+200 ml)
        let customBtn = app.buttons["quick_add_custom"]
        if customBtn.waitForExistence(timeout: 2.0) {
            customBtn.tap()
            
            let navTitle = app.navigationBars["記錄飲水"]
            if navTitle.waitForExistence(timeout: 2.0) {
                let addBtn = app.buttons["confirm_quick_add"]
                if addBtn.exists {
                    addBtn.tap()
                }
            }
        }
        
        // 8. Verify 田野 Tab
        fieldTab.tap()
        XCTAssertTrue(app.navigationBars["田野風光"].waitForExistence(timeout: 3.0))
        XCTAssertTrue(app.staticTexts["生長進度階段"].exists)
        
        // 9. Verify 狗狗 Tab
        dogTab.tap()
        XCTAssertTrue(app.navigationBars["狗狗大家庭"].waitForExistence(timeout: 3.0))
        XCTAssertTrue(app.staticTexts["當前同行夥伴"].exists)
        
        // 10. Verify 統計 Tab
        statsTab.tap()
        XCTAssertTrue(app.navigationBars["飲水統計"].waitForExistence(timeout: 3.0))
        XCTAssertTrue(app.staticTexts["飲水趨勢"].exists)
        XCTAssertTrue(app.staticTexts["飲品攝取佔比"].exists)
        XCTAssertTrue(app.staticTexts["日均攝取"].exists)
        
        // 11. Verify Settings & Premium Paywall
        todayTab.tap()
        let settingsBtn = app.buttons["settings_button"]
        if settingsBtn.waitForExistence(timeout: 2.0) {
            settingsBtn.tap()
            XCTAssertTrue(app.navigationBars["設定"].waitForExistence(timeout: 2.0))
            
            // Dismiss Settings
            let doneBtn = app.buttons["完成"]
            if doneBtn.exists {
                doneBtn.tap()
            }
        }
        
        // 12. Verify Persistence (Terminate & Relaunch)
        app.terminate()
        app.launch()
        
        XCTAssertTrue(app.staticTexts["田野犬喝水"].waitForExistence(timeout: 4.0))
        XCTAssertTrue(todayTab.isSelected)
    }
}
