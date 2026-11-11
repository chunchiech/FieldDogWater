package com.andy.fielddogwater.cooldown

import android.content.Context
import android.content.SharedPreferences
import androidx.test.core.app.ApplicationProvider
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class RecordCooldownManagerTest {

    private var currentTime = 1_000_000L
    private lateinit var prefs: SharedPreferences

    @Before
    fun setUp() {
        currentTime = 1_000_000L
        val context: Context = ApplicationProvider.getApplicationContext()
        prefs = context.getSharedPreferences("test_cooldown_prefs", Context.MODE_PRIVATE)
        prefs.edit().clear().commit()
    }

    @Test
    fun testInitialState_FreeUser_CanAdd_NoCooldown() {
        val manager = RecordCooldownManager(prefs = prefs, timeProvider = { currentTime })

        assertFalse(manager.isCoolingDown.value)
        assertEquals(0, manager.remainingSeconds.value)
        assertEquals("00:00", manager.cooldownFormatted.value)
        assertFalse(manager.hasUsedAdBonus.value)
        assertEquals(0, manager.extraAdAllowance.value)

        assertTrue(manager.canAddNewRecord(isPro = false))
        assertFalse(manager.canWatchAdForExtraRecord(isPro = false))
    }

    @Test
    fun testFreeUser_AddingRecord_Starts900SecondCooldown() {
        val manager = RecordCooldownManager(prefs = prefs, timeProvider = { currentTime })

        // Free user successfully persists a record
        manager.onRecordAddedSuccessfully(isPro = false, now = currentTime)

        assertTrue(manager.isCoolingDown.value)
        assertEquals(900, manager.remainingSeconds.value)
        assertEquals("15:00", manager.cooldownFormatted.value)
        assertFalse(manager.hasUsedAdBonus.value)
        assertEquals(0, manager.extraAdAllowance.value)

        assertFalse(manager.canAddNewRecord(isPro = false))
        assertTrue(manager.canWatchAdForExtraRecord(isPro = false))
    }

    @Test
    fun testFreeUser_CountdownTickerFormatting() {
        val manager = RecordCooldownManager(prefs = prefs, timeProvider = { currentTime })
        manager.onRecordAddedSuccessfully(isPro = false, now = currentTime)

        // Advance 1 second
        currentTime += 1_000L
        manager.updateState(currentTime)
        assertEquals(899, manager.remainingSeconds.value)
        assertEquals("14:59", manager.cooldownFormatted.value)

        // Advance 5 minutes (300 seconds)
        currentTime += 300_000L
        manager.updateState(currentTime)
        assertEquals(599, manager.remainingSeconds.value)
        assertEquals("09:59", manager.cooldownFormatted.value)

        // Advance to 5 seconds remaining
        currentTime = 1_000_000L + 895_000L
        manager.updateState(currentTime)
        assertEquals(5, manager.remainingSeconds.value)
        assertEquals("00:05", manager.cooldownFormatted.value)
    }

    @Test
    fun testFreeUser_WatchingRewardedAd_Unlocks1Record_DoesNotResetOrExtendTimer() {
        val manager = RecordCooldownManager(prefs = prefs, timeProvider = { currentTime })
        manager.onRecordAddedSuccessfully(isPro = false, now = currentTime)

        val initialExpiry = manager.getExpiryTimestampForTesting()
        assertEquals(currentTime + 900_000L, initialExpiry)

        // Advance 3 minutes into cooldown
        currentTime += 180_000L
        manager.updateState(currentTime)
        assertEquals(720, manager.remainingSeconds.value)
        assertEquals("12:00", manager.cooldownFormatted.value)

        // Watch Rewarded Ad
        val rewardClaimed = manager.claimAdRewardForExtraRecord(isPro = false, now = currentTime)
        assertTrue(rewardClaimed)

        // Cooldown timer is STRICTLY untouched: not reset, not extended!
        assertEquals(initialExpiry, manager.getExpiryTimestampForTesting())
        assertEquals(720, manager.remainingSeconds.value)
        assertEquals("12:00", manager.cooldownFormatted.value)
        assertTrue(manager.isCoolingDown.value)

        // 1 extra allowance unlocked, ad bonus marked as used
        assertTrue(manager.hasUsedAdBonus.value)
        assertEquals(1, manager.extraAdAllowance.value)

        // User can now add 1 record
        assertTrue(manager.canAddNewRecord(isPro = false))
        // Cannot watch ad again in the same cooldown cycle
        assertFalse(manager.canWatchAdForExtraRecord(isPro = false))

        // Duplicate claim attempt in same cycle is rejected
        assertFalse(manager.claimAdRewardForExtraRecord(isPro = false, now = currentTime))
    }

    @Test
    fun testFreeUser_ConsumingAdBonusAllowance_ContinuesOriginalCooldown() {
        val manager = RecordCooldownManager(prefs = prefs, timeProvider = { currentTime })
        manager.onRecordAddedSuccessfully(isPro = false, now = currentTime)

        val initialExpiry = manager.getExpiryTimestampForTesting()

        // Advance 5 minutes, claim ad bonus
        currentTime += 300_000L
        manager.claimAdRewardForExtraRecord(isPro = false, now = currentTime)
        assertEquals(1, manager.extraAdAllowance.value)

        // Advance 2 more minutes and add extra record
        currentTime += 120_000L // 7 minutes total elapsed, 8 minutes remaining
        manager.onRecordAddedSuccessfully(isPro = false, now = currentTime)

        // Allowance consumed
        assertEquals(0, manager.extraAdAllowance.value)
        assertTrue(manager.hasUsedAdBonus.value)

        // Cooldown timer STILL running from the original start!
        assertEquals(initialExpiry, manager.getExpiryTimestampForTesting())
        assertTrue(manager.isCoolingDown.value)
        assertEquals(480, manager.remainingSeconds.value) // 8 minutes = 480s
        assertEquals("08:00", manager.cooldownFormatted.value)

        // User is blocked again until cooldown finishes
        assertFalse(manager.canAddNewRecord(isPro = false))
        assertFalse(manager.canWatchAdForExtraRecord(isPro = false))
    }

    @Test
    fun testFreeUser_NaturalExpiration_ResetsAllBonusFlagsAndCounters() {
        val manager = RecordCooldownManager(prefs = prefs, timeProvider = { currentTime })
        manager.onRecordAddedSuccessfully(isPro = false, now = currentTime)

        // Claim ad reward
        currentTime += 100_000L
        manager.claimAdRewardForExtraRecord(isPro = false, now = currentTime)
        assertTrue(manager.hasUsedAdBonus.value)
        assertEquals(1, manager.extraAdAllowance.value)

        // Time expires naturally (past 900 seconds)
        currentTime = 1_000_000L + 900_001L
        manager.updateState(currentTime)

        // Cooldown expired and fully reset
        assertFalse(manager.isCoolingDown.value)
        assertEquals(0, manager.remainingSeconds.value)
        assertEquals("00:00", manager.cooldownFormatted.value)
        assertFalse(manager.hasUsedAdBonus.value)
        assertEquals(0, manager.extraAdAllowance.value)
        assertTrue(manager.canAddNewRecord(isPro = false))
        assertFalse(manager.canWatchAdForExtraRecord(isPro = false))

        // New record starts fresh clean cycle
        manager.onRecordAddedSuccessfully(isPro = false, now = currentTime)
        assertTrue(manager.isCoolingDown.value)
        assertFalse(manager.hasUsedAdBonus.value)
        assertEquals(0, manager.extraAdAllowance.value)
        assertTrue(manager.canWatchAdForExtraRecord(isPro = false))
    }

    @Test
    fun testProUser_AlwaysUnlimited_NoCooldown_NoAds() {
        val manager = RecordCooldownManager(prefs = prefs, timeProvider = { currentTime })

        assertTrue(manager.canAddNewRecord(isPro = true))
        assertFalse(manager.canWatchAdForExtraRecord(isPro = true))

        // Adding records does not start cooldown for PRO
        manager.onRecordAddedSuccessfully(isPro = true, now = currentTime)
        assertFalse(manager.isCoolingDown.value)
        assertEquals(0, manager.remainingSeconds.value)
        assertTrue(manager.canAddNewRecord(isPro = true))

        // Claiming ad bonus returns false for PRO
        assertFalse(manager.claimAdRewardForExtraRecord(isPro = true, now = currentTime))
    }

    @Test
    fun testPersistence_StateRestoresCorrectlyAcrossAppRestart() {
        val manager1 = RecordCooldownManager(prefs = prefs, timeProvider = { currentTime })
        manager1.onRecordAddedSuccessfully(isPro = false, now = currentTime)

        // Advance 200s and claim ad bonus
        currentTime += 200_000L
        manager1.claimAdRewardForExtraRecord(isPro = false, now = currentTime)

        val expiry1 = manager1.getExpiryTimestampForTesting()

        // Simulate app restart by creating manager2 with same SharedPreferences
        val manager2 = RecordCooldownManager(prefs = prefs, timeProvider = { currentTime })

        assertEquals(expiry1, manager2.getExpiryTimestampForTesting())
        assertTrue(manager2.isCoolingDown.value)
        assertEquals(700, manager2.remainingSeconds.value) // 900 - 200 = 700s
        assertTrue(manager2.hasUsedAdBonus.value)
        assertEquals(1, manager2.extraAdAllowance.value)
        assertTrue(manager2.canAddNewRecord(isPro = false))
    }
}
