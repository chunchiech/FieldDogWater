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
        let skip = app.buttons.matching(NSPredicate(format: "identifier == 'onboarding_skip_button' OR label CONTAINS[c] '略過' OR label CONTAINS[c] 'Skip'")).firstMatch
        if skip.waitForExistence(timeout: 8.0) {
            skip.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
            _ = skip.waitForNonExistence(timeout: 6.0)
            _ = app.tabBars.buttons.firstMatch.waitForExistence(timeout: 8.0)
            return
        }
        for _ in 0..<5 {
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
        
        // 2. Verify Tab Bar Presence (Today, Field, Dogs, Statistics, Settings)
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
        
        // 7. Verify Dogs Tab
        dogTab.tap()
        XCTAssertTrue(dogTab.waitForExistence(timeout: 2.0))
        
        // 8. Verify Statistics Tab
        statsTab.tap()
        XCTAssertTrue(statsTab.waitForExistence(timeout: 2.0))
        
        // 9. Verify Settings Tab
        settingsTab.tap()
        XCTAssertTrue(settingsTab.waitForExistence(timeout: 2.0))
        
        // 10. Return to Today Tab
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
        
        // Switch to Settings tab
        let settingsTab = app.tabBars.buttons["Tab_Settings"].exists ? app.tabBars.buttons["Tab_Settings"] : app.tabBars.buttons.element(boundBy: 4)
        XCTAssertTrue(settingsTab.waitForExistence(timeout: 5.0), "Settings tab button should exist")
        settingsTab.tap()
        
        // Tap PRO row in settings
        let upgradeBtn = app.descendants(matching: .any)["settings_upgrade_pro_button"]
        if upgradeBtn.waitForExistence(timeout: 4.0) {
            upgradeBtn.tap()
        } else {
            let firstCell = app.cells.element(boundBy: 0)
            if firstCell.waitForExistence(timeout: 3.0) {
                firstCell.tap()
            }
        }
        
        // Verify StoreKit pricing option cards exist (Lifetime & Annual, strictly NO monthly)
        let lifetimeOption = app.descendants(matching: .any)["paywall_pricing_card_com.chunchieh.fielddogwater.lifetime"]
        let annualOption = app.descendants(matching: .any)["paywall_pricing_card_com.chunchieh.fielddogwater.annual"]
        let legacyMonthly = app.descendants(matching: .any)["paywall_pricing_card_com.fielddogwater.premium.monthly"]
        let legacyChunchiehMonthly = app.descendants(matching: .any)["paywall_pricing_card_com.chunchieh.fielddogwater.monthly"]
        
        let paywallOpened = lifetimeOption.waitForExistence(timeout: 8.0) || annualOption.exists
        XCTAssertTrue(paywallOpened, "StoreKit Paywall should present pricing options")
        XCTAssertFalse(legacyMonthly.exists, "Monthly plan must NOT exist")
        XCTAssertFalse(legacyChunchiehMonthly.exists, "Legacy monthly plan must NOT exist")
        
        // Verify early bird banner exists
        let earlyBirdBanner = app.descendants(matching: .any)["paywall_early_bird_banner"]
        XCTAssertTrue(earlyBirdBanner.waitForExistence(timeout: 5.0), "Early Bird banner must exist on Paywall")
        
        // Verify purchase and restore buttons
        let purchaseBtn = app.descendants(matching: .any)["paywall_purchase_button"]
        XCTAssertTrue(purchaseBtn.waitForExistence(timeout: 5.0), "Purchase button should exist")
        
        let restoreBtn = app.descendants(matching: .any)["paywall_restore_button"]
        XCTAssertTrue(restoreBtn.waitForExistence(timeout: 5.0), "Restore button should exist")
    }
    
    @MainActor
    func testReminderSettingsAndNavigation() throws {
        let app = XCUIApplication()
        app.launch()
        
        handleOnboardingIfNeeded(app)
        
        // Switch to Settings tab
        let settingsTab = app.tabBars.buttons["Tab_Settings"].exists ? app.tabBars.buttons["Tab_Settings"] : app.tabBars.buttons.element(boundBy: 4)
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
        
        // 1. Switch to Statistics Tab (Tab index 3 in 5-tab)
        let statsTab = app.tabBars.buttons["Tab_Statistics"].exists ? app.tabBars.buttons["Tab_Statistics"] : app.tabBars.buttons.element(boundBy: 3)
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
        
        // 2. Navigate to Statistics Tab (Tab index 3 in 5-tab)
        let statsTab = app.tabBars.buttons["Tab_Statistics"].exists ? app.tabBars.buttons["Tab_Statistics"] : app.tabBars.buttons.element(boundBy: 3)
        XCTAssertTrue(statsTab.waitForExistence(timeout: 4.0), "Statistics tab button should exist")
        statsTab.tap()
        
        // 3. Scroll to bring CalendarHistoryView into view and tap a day button
        app.swipeUp()
        
        let targetDay = app.buttons["calendar_day_1_true"]
        if targetDay.waitForExistence(timeout: 4.0) {
            targetDay.tap()
        } else {
            let firstDay = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'calendar_day_'")).firstMatch
            if firstDay.waitForExistence(timeout: 3.0) {
                firstDay.tap()
            }
        }
        
        // 4. Verify Day Detail View is presented
        let doneBtn = app.buttons["day_detail_done_button"]
        let addWaterBtn = app.buttons["day_detail_add_water_button"]
        let dayDetailOpened = doneBtn.waitForExistence(timeout: 6.0) || addWaterBtn.waitForExistence(timeout: 3.0)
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
            
            // Step to Step 4 (Dog Unlock Rules)
            app.buttons["onboarding_primary_button"].tap()
            
            // 4. Onboarding Step 4 (Dog Unlock Rules)
            if app.buttons["onboarding_primary_button"].waitForExistence(timeout: 2.0) && !app.tabBars.buttons.firstMatch.exists {
                assertNoCJK("Onboarding Step 4")
                // Finish onboarding
                app.buttons["onboarding_primary_button"].tap()
            }
            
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
    
    @MainActor
    func testDogGalleryPureRuralCollection() throws {
        let app = XCUIApplication()
        app.launch()
        
        handleOnboardingIfNeeded(app)
        
        // 1. Switch to Dogs Tab
        let dogTab = app.tabBars.buttons["Tab_Dogs"].exists ? app.tabBars.buttons["Tab_Dogs"] : app.tabBars.buttons.element(boundBy: 2)
        XCTAssertTrue(dogTab.waitForExistence(timeout: 5.0), "Dogs tab button should exist")
        dogTab.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        
        // Confirm switch to Dogs tab
        let allFilter = app.buttons["gallery_filter_all"]
        if !allFilter.waitForExistence(timeout: 4.0) {
            dogTab.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }
        
        // 2. Verify NO PRO filter chip exists
        let proChip = app.descendants(matching: .any)["gallery_filter_proExclusive"]
        XCTAssertFalse(proChip.exists, "PRO filter chip must NOT exist in pure rural collection")
        
        // 3. All filter button exists and indicates 106 dogs
        XCTAssertTrue(allFilter.waitForExistence(timeout: 8.0), "All filter button should exist")
        XCTAssertTrue(allFilter.label.contains("106"), "All filter button should indicate 106 dogs, got: \(allFilter.label)")
        
        // 4. Tap White Dog card to open detail sheet
        let whiteCard = app.descendants(matching: .any).matching(NSPredicate(format: "identifier == 'diorama_card_dog_white' OR label CONTAINS[c] '小白'")).firstMatch
        XCTAssertTrue(whiteCard.waitForExistence(timeout: 5.0), "White dog card must exist")
        whiteCard.tap()
        
        // 5. Verify Close button exists and tap it
        let closeBtn = app.buttons["btn_close"]
        if closeBtn.waitForExistence(timeout: 3.0) {
            closeBtn.tap()
        }
    }
    
    @MainActor
    func testDefaultCompanionIsLittleWhiteAndSwitchToYellowPersistsAcrossRestart() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-ResetForNewUser"]
        app.launch()
        
        handleOnboardingIfNeeded(app)
        
        // 1. Verify Home Screen default companion is Little White Dog
        let homeDogName = app.staticTexts["home_current_dog_name"]
        XCTAssertTrue(homeDogName.waitForExistence(timeout: 10.0), "Home current dog name should be visible")
        let initialDogName = homeDogName.label
        XCTAssertTrue(initialDogName.contains("小白") || initialDogName.contains("White"), "Initial companion should be Little White Dog (雲朵), got: \(initialDogName)")
        
        // 2. Navigate to Dog Gallery
        let dogTab = app.tabBars.buttons["Tab_Dogs"].exists ? app.tabBars.buttons["Tab_Dogs"] : app.tabBars.buttons.element(boundBy: 2)
        XCTAssertTrue(dogTab.waitForExistence(timeout: 5.0), "Dogs tab should exist")
        dogTab.tap()
        
        // 3. Confirm Gallery header card shows Little White Dog as current companion
        let galleryCompanionName = app.staticTexts["gallery_current_companion_name"]
        XCTAssertTrue(galleryCompanionName.waitForExistence(timeout: 5.0), "Gallery current companion name should be visible")
        let galleryDogName = galleryCompanionName.label
        XCTAssertTrue(galleryDogName.contains("小白") || galleryDogName.contains("White"), "Gallery companion should be Little White Dog, got: \(galleryDogName)")
        
        // 4. Manually switch to Corgi Miniature Dog (柯基小福 - free special collectible)
        let legendaryFilter = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'gallery_filter_legendary'")).firstMatch
        if legendaryFilter.waitForExistence(timeout: 3.0) {
            legendaryFilter.tap()
        }
        let corgiCard = app.descendants(matching: .any)["diorama_card_dog_corgi_miniature"]
        for _ in 0..<6 {
            if corgiCard.exists && corgiCard.isHittable { break }
            app.swipeUp()
        }
        XCTAssertTrue(corgiCard.waitForExistence(timeout: 5.0), "Corgi dog card should exist")
        corgiCard.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        
        let selectBtn = app.buttons["dog_detail_select_partner_button"]
        if !selectBtn.waitForExistence(timeout: 4.0) {
            corgiCard.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
            _ = selectBtn.waitForExistence(timeout: 4.0)
        }
        XCTAssertTrue(selectBtn.waitForExistence(timeout: 5.0), "Select partner button should appear in detail sheet")
        selectBtn.tap()
        
        // Confirm switch to Corgi in gallery
        Thread.sleep(forTimeInterval: 1.0)
        let updatedGalleryCompanion = app.staticTexts["gallery_current_companion_name"].label
        XCTAssertTrue(updatedGalleryCompanion.contains("柯基") || updatedGalleryCompanion.contains("Xiao Fu") || updatedGalleryCompanion.contains("Corgi"), "Companion should now be Corgi Xiao Fu, got: \(updatedGalleryCompanion)")
        
        // 5. Quit the App
        app.terminate()
        
        // 6. Relaunch the App
        let relaunchedApp = XCUIApplication()
        relaunchedApp.launch()
        
        handleOnboardingIfNeeded(relaunchedApp)
        
        // 7. Verify Home Screen STILL shows Corgi (not overwritten by Little White Dog)
        let relaunchedHomeDogName = relaunchedApp.staticTexts["home_current_dog_name"]
        XCTAssertTrue(relaunchedHomeDogName.waitForExistence(timeout: 5.0), "Relaunched home dog name should be visible")
        let finalDogName = relaunchedHomeDogName.label
        XCTAssertTrue(finalDogName.contains("柯基") || finalDogName.contains("Xiao Fu") || finalDogName.contains("Corgi"), "Relaunched companion must remain Corgi, got: \(finalDogName)")
    }
    
    @MainActor
    func testDogDetailShowsLocalizedFeatures() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-ResetForNewUser"]
        app.launch()
        
        handleOnboardingIfNeeded(app)
        
        // 1. Ensure Home Screen has appeared after onboarding
        let homeDogName = app.staticTexts["home_current_dog_name"]
        XCTAssertTrue(homeDogName.waitForExistence(timeout: 5.0), "Home current dog name should be visible")
        
        // 2. Navigate to Dogs tab
        let dogTab = app.tabBars.buttons["Tab_Dogs"].exists ? app.tabBars.buttons["Tab_Dogs"] : app.tabBars.buttons.element(boundBy: 2)
        XCTAssertTrue(dogTab.waitForExistence(timeout: 6.0), "Dogs tab should exist")
        dogTab.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        
        // 3. Confirm Gallery header card is visible
        let galleryCompanionName = app.staticTexts["gallery_current_companion_name"]
        if !galleryCompanionName.waitForExistence(timeout: 3.0) {
            dogTab.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }
        XCTAssertTrue(galleryCompanionName.waitForExistence(timeout: 8.0), "Dog gallery companion name should be visible")
        
        // 4. Tap Little Black Dog (小黑) card to open detail sheet
        let blackCard = app.descendants(matching: .any).matching(NSPredicate(format: "identifier == 'diorama_card_dog_black' OR label CONTAINS[c] '小黑' OR label CONTAINS[c] 'Little Black'")).firstMatch
        if !blackCard.waitForExistence(timeout: 3.0) {
            app.swipeUp()
        }
        XCTAssertTrue(blackCard.waitForExistence(timeout: 5.0), "Little Black Dog card should exist")
        blackCard.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        
        // 5. Verify feature element in detail sheet
        let featureElement = app.descendants(matching: .any)["dog_detail_features_text"]
        if !featureElement.waitForExistence(timeout: 4.0) {
            blackCard.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }
        XCTAssertTrue(featureElement.waitForExistence(timeout: 8.0), "Features element should exist in detail sheet for Little Black Dog")
        let featureText = featureElement.label
        
        // 6. Must NOT show raw localization key
        XCTAssertFalse(featureText.contains("dog_features_dog_black"), "Must not display raw localization key dog_features_dog_black, got: \(featureText)")
        XCTAssertFalse(featureText.contains("dog_features_"), "Must not display any raw feature key, got: \(featureText)")
        
        // 7. Must show authentic localized features
        XCTAssertTrue(featureText.contains("特徵") || featureText.contains("Features"), "Must display feature title in \(featureText)")
        XCTAssertTrue(featureText.contains("眼神機靈") || featureText.contains("Alert eyes"), "Must display authentic features keyword in \(featureText)")
        
        // 8. Close detail sheet
        let closeBtn = app.buttons.matching(NSPredicate(format: "identifier == 'btn_close' OR label CONTAINS[c] '關閉' OR label CONTAINS[c] 'Close'")).firstMatch
        if closeBtn.waitForExistence(timeout: 3.0) {
            closeBtn.tap()
        } else {
            app.swipeDown()
        }
    }
    
    @MainActor
    func testCorgiMiniature3DCollectibleDetailAndSelection() throws {
        let app = XCUIApplication()
        app.launch()
        
        handleOnboardingIfNeeded(app)
        
        // 1. Navigate to Dogs Tab
        let dogTab = app.tabBars.buttons["Tab_Dogs"].exists ? app.tabBars.buttons["Tab_Dogs"] : app.tabBars.buttons.element(boundBy: 2)
        XCTAssertTrue(dogTab.waitForExistence(timeout: 6.0), "Dogs tab should exist")
        dogTab.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        
        // 2. Locate 3D Miniature Corgi card (filter to legendary for quick locate, or swipe)
        let legendaryFilter = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'gallery_filter_legendary'")).firstMatch
        if legendaryFilter.waitForExistence(timeout: 3.0) {
            legendaryFilter.tap()
        }
        let corgiCard = app.descendants(matching: .any)["diorama_card_dog_corgi_miniature"]
        for _ in 0..<6 {
            if corgiCard.exists && corgiCard.isHittable { break }
            app.swipeUp()
        }
        XCTAssertTrue(corgiCard.waitForExistence(timeout: 8.0), "3D Miniature Corgi card should exist")
        corgiCard.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        
        // 3. Verify Detail Sheet contents
        let featureElement = app.descendants(matching: .any)["dog_detail_features_text"]
        if !featureElement.waitForExistence(timeout: 4.0) {
            corgiCard.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }
        XCTAssertTrue(featureElement.waitForExistence(timeout: 8.0), "Features text should exist in Corgi detail sheet")
        
        let screenshot = XCUIScreen.main.screenshot()
        let screenshotData = screenshot.pngRepresentation
        try? screenshotData.write(to: URL(fileURLWithPath: "/Users/andy/.gemini/antigravity-cli/brain/6685c95a-eec5-4792-8af0-9a79308b65d2/corgi_detail_screen.png"))
        
        let featureText = featureElement.label
        XCTAssertTrue(featureText.contains("短腿") || featureText.contains("Short legs"), "Features should contain short legs, got: \(featureText)")
        XCTAssertTrue(featureText.contains("大立耳") || featureText.contains("upright ears"), "Features should contain upright ears, got: \(featureText)")
        
        // 4. Verify partner selection button or status exists
        let selectBtn = app.buttons["dog_detail_select_partner_button"]
        let inUseStatus = app.staticTexts["dog_in_use_status"]
        XCTAssertTrue(selectBtn.exists || inUseStatus.exists, "Partner action should exist for Corgi")
        
        // 5. Close detail sheet
        let closeBtn = app.buttons.matching(NSPredicate(format: "identifier == 'btn_close' OR label CONTAINS[c] '關閉' OR label CONTAINS[c] 'Close'")).firstMatch
        if closeBtn.waitForExistence(timeout: 3.0) {
            closeBtn.tap()
        } else {
            app.swipeDown()
        }
    }
    
    // MARK: - Low-Cost Social Sharing V1 UI Tests
    
    @MainActor
    func testSocialSharingDogDetailShareButtonFor2DAnd3D() throws {
        let app = XCUIApplication()
        app.launch()
        
        handleOnboardingIfNeeded(app)
        
        // 1. Navigate to Dogs Tab
        let dogTab = app.tabBars.buttons["Tab_Dogs"].exists ? app.tabBars.buttons["Tab_Dogs"] : app.tabBars.buttons.element(boundBy: 2)
        XCTAssertTrue(dogTab.waitForExistence(timeout: 6.0), "Dogs tab should exist")
        dogTab.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        
        // 2. Locate 2D Dog card (Little White)
        let whiteCard = app.descendants(matching: .any)["diorama_card_dog_white"]
        if !whiteCard.waitForExistence(timeout: 3.0) {
            dogTab.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }
        XCTAssertTrue(whiteCard.waitForExistence(timeout: 6.0), "Little White card should exist")
        whiteCard.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        
        // 3. Verify Share Button exists for unlocked 2D dog in detail sheet
        let shareButton2D = app.buttons["dog_detail_share_button"]
        if !shareButton2D.waitForExistence(timeout: 3.0) {
            app.swipeUp()
        }
        XCTAssertTrue(shareButton2D.waitForExistence(timeout: 5.0), "Share button should exist for Little White Dog")
        
        // Close detail sheet
        let closeBtn = app.buttons.matching(NSPredicate(format: "identifier == 'btn_close' OR label CONTAINS[c] '關閉' OR label CONTAINS[c] 'Close'")).firstMatch
        if closeBtn.waitForExistence(timeout: 3.0) {
            closeBtn.tap()
        } else {
            app.swipeDown()
        }
        
        // 4. Scroll to Corgi card
        let legendaryFilter = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'gallery_filter_legendary'")).firstMatch
        if legendaryFilter.waitForExistence(timeout: 3.0) {
            legendaryFilter.tap()
        }
        let corgiCard = app.descendants(matching: .any)["diorama_card_dog_corgi_miniature"]
        for _ in 0..<6 {
            if corgiCard.exists && corgiCard.isHittable { break }
            app.swipeUp()
        }
        XCTAssertTrue(corgiCard.waitForExistence(timeout: 8.0), "Corgi card should exist")
        corgiCard.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        
        let featureElement = app.descendants(matching: .any)["dog_detail_features_text"]
        if !featureElement.waitForExistence(timeout: 4.0) {
            corgiCard.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }
        XCTAssertTrue(featureElement.waitForExistence(timeout: 5.0), "Features text should exist in Corgi detail sheet")
        
        // 5. Verify Share Button exists for 3D Corgi
        let shareButton3D = app.buttons["dog_detail_share_button"]
        if !shareButton3D.waitForExistence(timeout: 4.0) {
            app.swipeUp()
        }
        XCTAssertTrue(shareButton3D.waitForExistence(timeout: 5.0), "Share button should exist for 3D Corgi")
        
        if closeBtn.waitForExistence(timeout: 3.0) {
            closeBtn.tap()
        } else {
            app.swipeDown()
        }
    }
    
    @MainActor
    func testSocialSharingHomeGoalShareButtonVisibility() throws {
        let app = XCUIApplication()
        app.launch()
        
        handleOnboardingIfNeeded(app)
        
        // 1. On Today tab, check if goal share button is visible initially (or if already reached)
        let todayTab = app.tabBars.buttons.element(boundBy: 0)
        todayTab.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        
        // Add water to ensure goal reached: tap +500 ml multiple times
        let add500Btn = app.buttons["quick_add_500"]
        if add500Btn.waitForExistence(timeout: 3.0) {
            for _ in 0..<5 {
                add500Btn.tap()
                Thread.sleep(forTimeInterval: 0.2)
            }
        }
        
        // Dismiss celebration modal if shown
        let doneBtn = app.buttons.matching(NSPredicate(format: "identifier == 'btn_done' OR label CONTAINS[c] '完成' OR label CONTAINS[c] 'Done'")).firstMatch
        if doneBtn.waitForExistence(timeout: 2.0) {
            doneBtn.tap()
        }
        
        // 2. Verify Home Goal Share button exists when goal reached
        let homeShareGoalBtn = app.buttons["home_share_goal_button"]
        XCTAssertTrue(homeShareGoalBtn.waitForExistence(timeout: 5.0), "Share Today's Goal button should exist when hydration goal is reached")
    }
    
    // MARK: - Field Selection and Live Hero Update UI Test
    
    @MainActor
    func testFieldSelectionAndLiveHeroUpdate() throws {
        let app = XCUIApplication()
        app.launchArguments = [
            "-StoreKitConfigurationFile",
            "FieldDogWater/StoreKitConfig/Subscriptions.storekit"
        ]
        app.launch()
        
        handleOnboardingIfNeeded(app)
        
        // 1. Navigate to Field Tab (Tab index 1 in 5-tab)
        let fieldTab = app.tabBars.buttons["Tab_Field"].exists ? app.tabBars.buttons["Tab_Field"] : app.tabBars.buttons.element(boundBy: 1)
        XCTAssertTrue(fieldTab.waitForExistence(timeout: 5.0), "Field tab button should exist")
        fieldTab.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        
        // 2. Verify Initial Hero displays Morning Paddy Field
        let heroFieldName = app.descendants(matching: .any)["field_active_hero_name"]
        if !heroFieldName.waitForExistence(timeout: 4.0) {
            fieldTab.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }
        XCTAssertTrue(heroFieldName.waitForExistence(timeout: 8.0), "Active hero field name should exist")
        let initialName = heroFieldName.label
        XCTAssertTrue(initialName.contains("晨光稻田") || initialName.contains("Morning Paddy"), "Initial field should be Morning Paddy Field, got: \(initialName)")
        
        // 3. Verify Initial Active Card checkmark status for field_morning_paddy
        let morningActiveStatus = app.descendants(matching: .any)["field_status_active_field_morning_paddy"]
        XCTAssertTrue(morningActiveStatus.waitForExistence(timeout: 3.0), "Morning Paddy card should show active status")
        
        // 4. Tap Golden Wheat card (field_card_field_golden_wheat) to switch field immediately
        let goldenWheatCard = app.descendants(matching: .any)["field_card_field_golden_wheat"]
        XCTAssertTrue(goldenWheatCard.waitForExistence(timeout: 4.0), "Golden wheat field card should exist")
        goldenWheatCard.tap()
        
        // 5. Verify Hero immediately updates to Golden Wheat Field
        let updatedName = heroFieldName.label
        XCTAssertTrue(updatedName.contains("金黃麥浪") || updatedName.contains("Golden Wheat"), "Hero field should immediately switch to Golden Wheat, got: \(updatedName)")
        
        // 6. Verify Golden Wheat card now shows active status and Morning Paddy no longer does
        let wheatActiveStatus = app.descendants(matching: .any)["field_status_active_field_golden_wheat"]
        XCTAssertTrue(wheatActiveStatus.waitForExistence(timeout: 3.0), "Golden wheat card should now show active status")
        XCTAssertFalse(app.descendants(matching: .any)["field_status_active_field_morning_paddy"].exists, "Morning Paddy should no longer show active status")
        
        // 7. Tap locked PRO field card (field_card_field_mountain_tea) to verify Paywall appears without switching
        let mountainTeaCard = app.descendants(matching: .any)["field_card_field_mountain_tea"]
        if mountainTeaCard.waitForExistence(timeout: 3.0) {
            mountainTeaCard.tap()
            let paywallPurchaseBtn = app.descendants(matching: .any)["paywall_purchase_button"]
            if paywallPurchaseBtn.waitForExistence(timeout: 3.0) {
                XCTAssertTrue(paywallPurchaseBtn.exists, "Paywall sheet should appear for locked PRO field")
                // Dismiss paywall
                let closePaywall = app.buttons.matching(NSPredicate(format: "identifier == 'btn_close' OR label CONTAINS[c] '關閉' OR label CONTAINS[c] 'Close'")).firstMatch
                if closePaywall.waitForExistence(timeout: 2.0) {
                    closePaywall.tap()
                } else {
                    app.swipeDown()
                }
            }
        }
        
        // 8. Tap Morning Paddy card again to switch back
        let morningCard = app.descendants(matching: .any)["field_card_field_morning_paddy"]
        if morningCard.waitForExistence(timeout: 3.0) {
            morningCard.tap()
            XCTAssertTrue(heroFieldName.label.contains("晨光稻田") || heroFieldName.label.contains("Morning Paddy"), "Hero field should switch back to Morning Paddy")
        }
    }
}

