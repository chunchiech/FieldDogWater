package com.andy.fielddogwater.billing

import android.content.Context
import androidx.test.core.app.ApplicationProvider
import com.andy.fielddogwater.R
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import java.util.Locale

@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class AnnualSubscriptionNoTrialTest {

    private lateinit var context: Context

    @Before
    fun setUp() {
        context = ApplicationProvider.getApplicationContext()
    }

    @Test
    fun testChinesePaywallStringsHaveNoTrialMentions() {
        val config = context.resources.configuration
        config.setLocale(Locale.TRADITIONAL_CHINESE)
        val zhContext = context.createConfigurationContext(config)

        val btnText = zhContext.getString(R.string.premium_button_start_subscription)
        assertEquals("立即訂閱", btnText)

        val badgeText = zhContext.getString(R.string.premium_plan_annual_badge)
        assertEquals("早鳥特惠", badgeText)

        val bullet1 = zhContext.getString(R.string.premium_plan_annual_bullet1)
        assertFalse("Bullet 1 must not mention 試用", bullet1.contains("試用"))
        assertTrue("Bullet 1 must mention 自動續訂", bullet1.contains("自動續訂"))

        val bullet2 = zhContext.getString(R.string.premium_plan_annual_bullet2)
        assertFalse("Bullet 2 must not mention 試用結束後", bullet2.contains("試用"))

        val thenPrice = zhContext.getString(R.string.premium_plan_annual_then_price, "NT$390 / 年")
        assertFalse("thenPrice must not mention 試用結束後", thenPrice.contains("試用"))
        assertTrue("thenPrice must format cleanly", thenPrice.contains("NT$390 / 年"))

        val notice = zhContext.getString(R.string.premium_subscription_notice)
        assertFalse("Subscription notice must not mention 試用", notice.contains("試用"))
        assertTrue("Subscription notice must mention 自動續訂", notice.contains("自動續訂"))
    }

    @Test
    fun testEnglishPaywallStringsHaveNoTrialMentions() {
        val config = context.resources.configuration
        config.setLocale(Locale.US)
        val enContext = context.createConfigurationContext(config)

        val btnText = enContext.getString(R.string.premium_button_start_subscription)
        assertEquals("Subscribe Now", btnText)

        val badgeText = enContext.getString(R.string.premium_plan_annual_badge)
        assertEquals("Early Bird", badgeText)

        val bullet1 = enContext.getString(R.string.premium_plan_annual_bullet1)
        assertFalse("Bullet 1 must not mention trial", bullet1.contains("trial", ignoreCase = true))
        assertTrue("Bullet 1 must mention Auto-renews yearly", bullet1.contains("Auto-renews yearly", ignoreCase = true))

        val bullet2 = enContext.getString(R.string.premium_plan_annual_bullet2)
        assertFalse("Bullet 2 must not mention trial", bullet2.contains("trial", ignoreCase = true))

        val thenPrice = enContext.getString(R.string.premium_plan_annual_then_price, "NT$390 / year")
        assertFalse("thenPrice must not mention trial", thenPrice.contains("trial", ignoreCase = true))
        assertTrue("thenPrice must format cleanly", thenPrice.contains("NT$390 / year"))

        val notice = enContext.getString(R.string.premium_subscription_notice)
        assertFalse("Subscription notice must not mention trial", notice.contains("trial", ignoreCase = true))
    }
}
