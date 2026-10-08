package com.andy.fielddogwater

import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onNodeWithText
import androidx.test.ext.junit.runners.AndroidJUnit4
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith

@RunWith(AndroidJUnit4::class)
class HydrationUiTest {

    @get:Rule
    val composeTestRule = createAndroidComposeRule<MainActivity>()

    @Test
    fun testOnboardingOrHomeScreenDisplayed() {
        val onboardingNode = composeTestRule.onNodeWithText("FieldDogWater 🐕🌾")
        val homeNode = composeTestRule.onNodeWithText("FieldDogWater 🐕")

        try {
            onboardingNode.assertIsDisplayed()
        } catch (_: Throwable) {
            homeNode.assertIsDisplayed()
        }
    }
}
