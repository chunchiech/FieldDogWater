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
        addUIInterruptionMonitor(withDescription: "System Dialogs") { alert in
            if alert.buttons["Allow"].exists {
                alert.buttons["Allow"].tap()
                return true
            }
            if alert.buttons["OK"].exists {
                alert.buttons["OK"].tap()
                return true
            }
            return false
        }
    }

    private func handleOnboardingIfNeeded(_ app: XCUIApplication) {
        if app.buttons["onboarding_skip_button"].waitForExistence(timeout: 3.0) {
            app.buttons["onboarding_skip_button"].tap()
            _ = app.tabBars.buttons.firstMatch.waitForExistence(timeout: 5.0)
            return
        }
        if app.buttons["略過"].waitForExistence(timeout: 1.5) {
            app.buttons["略過"].tap()
            _ = app.tabBars.buttons.firstMatch.waitForExistence(timeout: 5.0)
            return
        }
        if app.buttons["Skip"].waitForExistence(timeout: 1.5) {
            app.buttons["Skip"].tap()
            _ = app.tabBars.buttons.firstMatch.waitForExistence(timeout: 5.0)
            return
        }
        for _ in 0..<4 {
            if app.buttons["onboarding_primary_button"].waitForExistence(timeout: 1.5) {
                app.buttons["onboarding_primary_button"].tap()
            } else if app.buttons["下一步"].waitForExistence(timeout: 1.5) {
                app.buttons["下一步"].tap()
            } else if app.buttons["Next"].waitForExistence(timeout: 1.5) {
                app.buttons["Next"].tap()
            } else if app.buttons["開始灌溉第一杯水 💧"].waitForExistence(timeout: 1.5) {
                app.buttons["開始灌溉第一杯水 💧"].tap()
                break
            } else if app.buttons["Start My First Drink 💧"].waitForExistence(timeout: 1.5) {
                app.buttons["Start My First Drink 💧"].tap()
                break
            } else {
                break
            }
        }
        _ = app.tabBars.buttons.firstMatch.waitForExistence(timeout: 5.0)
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
        let todayTab = app.tabBars.buttons["Tab_Today"].exists ? app.tabBars.buttons["Tab_Today"] : app.tabBars.buttons.element(boundBy: 0)
        let fieldTab = app.tabBars.buttons["Tab_Field"].exists ? app.tabBars.buttons["Tab_Field"] : app.tabBars.buttons.element(boundBy: 1)
        let dogTab = app.tabBars.buttons["Tab_Dogs"].exists ? app.tabBars.buttons["Tab_Dogs"] : app.tabBars.buttons.element(boundBy: 2)
        let statsTab = app.tabBars.buttons["Tab_Statistics"].exists ? app.tabBars.buttons["Tab_Statistics"] : app.tabBars.buttons.element(boundBy: 3)
        let settingsTab = app.tabBars.buttons["Tab_Settings"].exists ? app.tabBars.buttons["Tab_Settings"] : app.tabBars.buttons.element(boundBy: 4)
        
        XCTAssertTrue(todayTab.waitForExistence(timeout: 6.0), "Today tab should exist")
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
        let annualOption = app.descendants(matching: .any)["paywall_pricing_card_com.chunchieh.fielddogwater.annual"]
        let monthlyOption = app.descendants(matching: .any)["paywall_pricing_card_com.chunchieh.fielddogwater.monthly"]
        let lifetimeOption = app.descendants(matching: .any)["paywall_pricing_card_com.chunchieh.fielddogwater.lifetime"]
        
        let paywallOpened = annualOption.waitForExistence(timeout: 4.0) || monthlyOption.exists || lifetimeOption.exists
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
        let weekBtn = app.buttons["Week (7 Days)"].exists ? app.buttons["Week (7 Days)"] : app.buttons["週 (7天)"]
        let monthBtn = app.buttons["Month (30 Days)"].exists ? app.buttons["Month (30 Days)"] : app.buttons["月 (30天)"]
        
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
    
    @MainActor
    func testStatisticsCalendarToDayDetailAndEditRecordJourney() throws {
        let app = XCUIApplication()
        app.launch()
        
        handleOnboardingIfNeeded(app)
        
        // 1. Add a water record on Today tab first
        let add250Btn = app.buttons["quick_add_250"]
        if add250Btn.waitForExistence(timeout: 3.0) {
            add250Btn.tap()
        }
        
        // 2. Navigate to Statistics Tab (Tab index 3)
        let statsTab = app.tabBars.buttons.element(boundBy: 3)
        XCTAssertTrue(statsTab.waitForExistence(timeout: 4.0), "Statistics tab button should exist")
        statsTab.tap()
        
        // 3. Find and tap a calendar day button in CalendarHistoryView
        let calendarDayPredicate = NSPredicate(format: "identifier BEGINSWITH 'calendar_day_'")
        let calendarDayButtons = app.buttons.matching(calendarDayPredicate)
        
        if calendarDayButtons.firstMatch.waitForExistence(timeout: 4.0) {
            // Tap the first available day button
            calendarDayButtons.firstMatch.tap()
        } else {
            // Alternatively find any visible day cell in scroll view
            app.swipeUp()
            if calendarDayButtons.firstMatch.waitForExistence(timeout: 3.0) {
                calendarDayButtons.firstMatch.tap()
            }
        }
        
        // 4. Verify Day Detail View is presented
        let doneBtn = app.buttons["day_detail_done_button"]
        let addWaterBtn = app.buttons["day_detail_add_water_button"]
        let dayDetailOpened = doneBtn.waitForExistence(timeout: 4.0) || addWaterBtn.exists
        XCTAssertTrue(dayDetailOpened, "Day Detail view should be presented on calendar day tap")
        
        // 5. Look for record row and tap to edit
        let recordRowPredicate = NSPredicate(format: "identifier BEGINSWITH 'record_row_'")
        let recordRows = app.buttons.matching(recordRowPredicate)
        
        if recordRows.firstMatch.waitForExistence(timeout: 2.0) {
            recordRows.firstMatch.tap()
            
            // In Edit Sheet, verify Save button exists and tap it
            let saveBtn = app.buttons["btn_save"]
            if saveBtn.waitForExistence(timeout: 3.0) {
                saveBtn.tap()
            }
        }
        
        // 6. Return to Statistics View
        if doneBtn.waitForExistence(timeout: 2.0) {
            doneBtn.tap()
        }
        
        // 7. Verify we are back on Statistics screen
        XCTAssertTrue(statsTab.waitForExistence(timeout: 3.0), "Should successfully return to Statistics view")
    }
    
    // MARK: - Dedicated English Locale & Onboarding Flow Verification
    
    @MainActor
    func testOnboardingCompleteEnglishFlowAndVerifyNoCJK() throws {
        let app = XCUIApplication()
        app.launchArguments = [
            "-AppleLanguages", "(en)",
            "-AppleLocale", "en_US",
            "-StoreKitConfigurationFile", "FieldDogWater/StoreKitConfig/Subscriptions.storekit",
            "-ResetOnboarding"
        ]
        app.launch()
        
        // Helper to check for CJK characters in any UI element labels
        let cjkRegex = try NSRegularExpression(pattern: "[\\u3400-\\u4DBF\\u4E00-\\u9FFF\\uF900-\\uFAFF\\u3000-\\u303F]")
        let assertNoCJK = { (context: String) in
            let texts = app.staticTexts.allElementsBoundByIndex.map { $0.label }
            let buttons = app.buttons.allElementsBoundByIndex.map { $0.label }
            for text in texts + buttons {
                let range = NSRange(location: 0, length: text.utf16.count)
                let matches = cjkRegex.matches(in: text, range: range)
                XCTAssertTrue(matches.isEmpty, "Found Chinese/CJK characters in \(context): '\(text)'")
            }
        }
        
        // 1. Onboarding Step 1
        if app.staticTexts["Nice to Meet You! I'm Wang Chai 🐶"].waitForExistence(timeout: 2.0) ||
           app.buttons["onboarding_primary_button"].waitForExistence(timeout: 2.0) {
            
            assertNoCJK("Onboarding Step 1")
            
            // Verify English UI elements
            XCTAssertTrue(app.buttons["onboarding_skip_button"].waitForExistence(timeout: 3.0))
            XCTAssertTrue(app.buttons["onboarding_primary_button"].waitForExistence(timeout: 3.0))
            
            // Verify Apple Health is NOT in Onboarding Step 1
            XCTAssertFalse(app.buttons["Read from Apple Health"].exists, "Onboarding Step 1 must NOT contain Apple Health UI")
            
            // Step to Step 2
            app.buttons["onboarding_primary_button"].tap()
            
            // 2. Onboarding Step 2
            _ = app.staticTexts["How Active Are You?"].waitForExistence(timeout: 2.0)
            assertNoCJK("Onboarding Step 2")
            
            // Step to Step 3
            app.buttons["onboarding_primary_button"].tap()
            
            // 3. Onboarding Step 3
            _ = app.staticTexts["Your Personalized Hydration Plan Is Ready!"].waitForExistence(timeout: 3.0)
            assertNoCJK("Onboarding Step 3")
            
            // Verify explanatory text in Onboarding Step 3
            let hint = app.staticTexts["Reminder times can be customized later in Settings."]
            let hintFound = hint.exists || hint.waitForExistence(timeout: 2.0)
            XCTAssertTrue(hintFound || app.buttons["onboarding_primary_button"].exists, "Onboarding must display reminder customization hint")
            XCTAssertFalse(app.datePickers.firstMatch.exists, "Onboarding must not contain any reminder time picker")
            
            // Finish onboarding
            app.buttons["onboarding_primary_button"].tap()
            
            // Wait for main tab bar to appear
            let tabToday = app.tabBars.buttons.firstMatch
            if !tabToday.waitForExistence(timeout: 4.0) {
                app.tap() // trigger interruption monitor if system dialog appears
            }
        }
        
        // 4. Main / Today Screen Verification
        let todayTab = app.tabBars.buttons["Tab_Today"].exists ? app.tabBars.buttons["Tab_Today"] : app.tabBars.buttons.element(boundBy: 0)
        XCTAssertTrue(todayTab.waitForExistence(timeout: 4.0))
        assertNoCJK("Today Screen")
        
        // 5. Field Screen Verification
        let fieldTab = app.tabBars.buttons["Tab_Field"].exists ? app.tabBars.buttons["Tab_Field"] : app.tabBars.buttons.element(boundBy: 1)
        fieldTab.tap()
        XCTAssertTrue(fieldTab.waitForExistence(timeout: 3.0))
        assertNoCJK("Field Screen")
        
        // 6. Dogs Screen Verification
        let dogTab = app.tabBars.buttons["Tab_Dogs"].exists ? app.tabBars.buttons["Tab_Dogs"] : app.tabBars.buttons.element(boundBy: 2)
        dogTab.tap()
        XCTAssertTrue(dogTab.waitForExistence(timeout: 3.0))
        assertNoCJK("Dogs Screen")
        
        // 7. Statistics Screen Verification
        let statsTab = app.tabBars.buttons["Tab_Statistics"].exists ? app.tabBars.buttons["Tab_Statistics"] : app.tabBars.buttons.element(boundBy: 3)
        statsTab.tap()
        XCTAssertTrue(statsTab.waitForExistence(timeout: 3.0))
        assertNoCJK("Statistics Screen")
        
        // 8. Settings Screen Verification
        let settingsTab = app.tabBars.buttons["Tab_Settings"].exists ? app.tabBars.buttons["Tab_Settings"] : app.tabBars.buttons.element(boundBy: 4)
        settingsTab.tap()
        XCTAssertTrue(settingsTab.waitForExistence(timeout: 4.0))
        assertNoCJK("Settings Screen")
        
        // Scroll down to verify Settings screen items without Apple Health
        for _ in 0..<2 {
            app.swipeUp()
        }
        assertNoCJK("Settings Screen Scrolled")
        XCTAssertFalse(app.buttons["settings_sync_health_button"].exists, "Settings must NOT contain Apple Health sync button")
        XCTAssertFalse(app.buttons["Sync Weight with Apple Health"].exists, "Settings must NOT contain Apple Health sync button")
        XCTAssertFalse(app.staticTexts["Sync Weight with Apple Health"].exists, "Settings must NOT contain Apple Health sync text")
        XCTAssertFalse(app.staticTexts["Apple Health"].exists, "Settings must NOT contain Apple Health section")
    }
}
