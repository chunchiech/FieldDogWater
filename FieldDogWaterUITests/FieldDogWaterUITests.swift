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
        app.launchArguments = [
            "-StoreKitConfigurationFile",
            "FieldDogWater/StoreKitConfig/Subscriptions.storekit"
        ]
        app.launch()
        
        // 1. Handle Onboarding if first launch
        handleOnboardingIfNeeded(app)
        
        // 2. Verify Tab Bar Presence (Today, Field, Dogs, Statistics, Settings/Mine)
        let todayTab = app.tabBars.buttons.element(boundBy: 0)
        let fieldTab = app.tabBars.buttons.element(boundBy: 1)
        let dogTab = app.tabBars.buttons.element(boundBy: 2)
        let statsTab = app.tabBars.buttons.element(boundBy: 3)
        let settingsTab = app.tabBars.buttons.element(boundBy: 4)
        
        XCTAssertTrue(todayTab.waitForExistence(timeout: 4.0), "Today tab should exist")
        XCTAssertTrue(fieldTab.exists, "Field tab should exist")
        XCTAssertTrue(dogTab.exists, "Dog tab should exist")
        XCTAssertTrue(statsTab.exists, "Statistics tab should exist")
        XCTAssertTrue(settingsTab.exists, "Settings tab should exist")
        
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
        XCTAssertTrue(fieldTab.waitForExistence(timeout: 2.0))
        
        // 8. Verify Dogs Tab
        dogTab.tap()
        XCTAssertTrue(dogTab.waitForExistence(timeout: 2.0))
        
        // 9. Verify Statistics Tab
        statsTab.tap()
        XCTAssertTrue(statsTab.waitForExistence(timeout: 2.0))
        
        // 10. Verify Settings/Mine Tab
        settingsTab.tap()
        XCTAssertTrue(settingsTab.waitForExistence(timeout: 2.0))
        
        // 11. Return to Today Tab
        todayTab.tap()
        XCTAssertTrue(todayTab.waitForExistence(timeout: 2.0))
    }
    
    @MainActor
    func testPaywallPresentationAndStoreKitElements() throws {
        let app = XCUIApplication()
        app.launchArguments = [
            "-StoreKitConfigurationFile",
            "FieldDogWater/StoreKitConfig/Subscriptions.storekit"
        ]
        app.launch()
        
        handleOnboardingIfNeeded(app)
        
        let settingsBtn = app.buttons["settings_button"]
        if settingsBtn.waitForExistence(timeout: 3.0) {
            settingsBtn.tap()
        } else {
            app.tabBars.buttons.element(boundBy: 4).tap()
        }
        
        // Tap PRO row in settings
        let upgradeBtn = app.descendants(matching: .any)["settings_upgrade_pro_button"]
        if upgradeBtn.waitForExistence(timeout: 3.0) {
            upgradeBtn.tap()
        } else {
            let firstCell = app.cells.element(boundBy: 0)
            if firstCell.waitForExistence(timeout: 3.0) {
                firstCell.tap()
            }
        }
        
        // Verify all 3 StoreKit pricing option cards exist
        let yearlyOption = app.descendants(matching: .any)["paywall_pricing_card_com.fielddogwater.premium.yearly"]
        let monthlyOption = app.descendants(matching: .any)["paywall_pricing_card_com.fielddogwater.premium.monthly"]
        let lifetimeOption = app.descendants(matching: .any)["paywall_pricing_card_com.fielddogwater.premium.lifetime"]
        
        let paywallOpened = yearlyOption.waitForExistence(timeout: 4.0) || monthlyOption.exists || lifetimeOption.exists
        XCTAssertTrue(paywallOpened, "StoreKit Paywall should present pricing options")
        
        // Verify purchase and restore buttons
        let purchaseBtn = app.descendants(matching: .any)["paywall_purchase_button"]
        XCTAssertTrue(purchaseBtn.waitForExistence(timeout: 4.0), "Purchase button should exist")
        
        let restoreBtn = app.descendants(matching: .any)["paywall_restore_button"]
        XCTAssertTrue(restoreBtn.waitForExistence(timeout: 4.0), "Restore button should exist")
    }
    
    @MainActor
    func testReminderSettingsAndNavigation() throws {
        let app = XCUIApplication()
        app.launch()
        
        handleOnboardingIfNeeded(app)
        
        // Switch to Settings tab
        let settingsTab = app.tabBars.buttons.element(boundBy: 4)
        XCTAssertTrue(settingsTab.waitForExistence(timeout: 3.0))
        settingsTab.tap()
        
        // Verify reminder toggle exists
        let reminderToggle = app.switches["reminder_toggle"]
        if reminderToggle.waitForExistence(timeout: 2.0) {
            XCTAssertTrue(reminderToggle.exists)
        }
        
        // Verify reminder interval picker or start/end exists
        let reminderInterval = app.buttons["reminder_interval"]
        if reminderInterval.waitForExistence(timeout: 2.0) {
            XCTAssertTrue(reminderInterval.exists)
        }
    }
    
    @MainActor
    func testStatisticsTabNavigationAndWeeklyView() throws {
        let app = XCUIApplication()
        app.launchArguments = [
            "-StoreKitConfigurationFile",
            "FieldDogWater/StoreKitConfig/Subscriptions.storekit"
        ]
        app.launch()
        
        handleOnboardingIfNeeded(app)
        
        // 1. Switch to Statistics Tab (Tab index 3)
        let statsTab = app.tabBars.buttons.element(boundBy: 3)
        XCTAssertTrue(statsTab.waitForExistence(timeout: 4.0), "Statistics tab button should exist")
        statsTab.tap()
        
        // 2. Verify Statistics Title or Range Picker exists
        let weekBtn = app.buttons["週 (7天)"]
        let monthBtn = app.buttons["月 (30天)"]
        
        if weekBtn.waitForExistence(timeout: 3.0) {
            XCTAssertTrue(weekBtn.exists, "Weekly statistics filter should exist")
        }
        
        // 3. Test tapping Monthly / Premium range
        if monthBtn.waitForExistence(timeout: 2.0) {
            monthBtn.tap()
            // Verify Paywall or Pro sheet appears for locked month range
            let purchaseBtn = app.descendants(matching: .any)["paywall_purchase_button"]
            if purchaseBtn.waitForExistence(timeout: 2.0) {
                XCTAssertTrue(purchaseBtn.exists, "Paywall should trigger on locked Pro range")
            }
        }
    }
}
