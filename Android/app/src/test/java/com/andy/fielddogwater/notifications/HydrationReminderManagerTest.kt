package com.andy.fielddogwater.notifications

import android.content.Context
import androidx.test.core.app.ApplicationProvider
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

@RunWith(RobolectricTestRunner::class)
class HydrationReminderManagerTest {

    private lateinit var context: Context

    @Before
    fun setUp() {
        context = ApplicationProvider.getApplicationContext()
        // Reset default settings
        HydrationReminderManager.setNotificationsEnabled(context, true)
        HydrationReminderManager.setStartTime(context, 8, 0)
        HydrationReminderManager.setEndTime(context, 20, 0)
        HydrationReminderManager.setIntervalMinutes(context, 120)
        HydrationReminderManager.setQuietHoursEnabled(context, true)
        HydrationReminderManager.setQuietStartTime(context, 22, 0)
        HydrationReminderManager.setQuietEndTime(context, 7, 0)
    }

    @Test
    fun isInQuietHours_whenSpanningMidnight_evaluatesCorrectly() {
        // Quiet 22:00 to 07:00
        val qStartH = 22
        val qStartM = 0
        val qEndH = 7
        val qEndM = 0

        // Inside quiet hours
        assertTrue(HydrationReminderManager.isInQuietHours(22, 0, qStartH, qStartM, qEndH, qEndM))
        assertTrue(HydrationReminderManager.isInQuietHours(23, 30, qStartH, qStartM, qEndH, qEndM))
        assertTrue(HydrationReminderManager.isInQuietHours(0, 0, qStartH, qStartM, qEndH, qEndM))
        assertTrue(HydrationReminderManager.isInQuietHours(6, 59, qStartH, qStartM, qEndH, qEndM))

        // Outside quiet hours
        assertFalse(HydrationReminderManager.isInQuietHours(7, 0, qStartH, qStartM, qEndH, qEndM))
        assertFalse(HydrationReminderManager.isInQuietHours(12, 0, qStartH, qStartM, qEndH, qEndM))
        assertFalse(HydrationReminderManager.isInQuietHours(21, 59, qStartH, qStartM, qEndH, qEndM))
    }

    @Test
    fun isInQuietHours_whenWithinSameDay_evaluatesCorrectly() {
        // Quiet 13:00 to 14:00 (afternoon nap)
        val qStartH = 13
        val qStartM = 0
        val qEndH = 14
        val qEndM = 0

        assertTrue(HydrationReminderManager.isInQuietHours(13, 0, qStartH, qStartM, qEndH, qEndM))
        assertTrue(HydrationReminderManager.isInQuietHours(13, 30, qStartH, qStartM, qEndH, qEndM))
        assertFalse(HydrationReminderManager.isInQuietHours(14, 0, qStartH, qStartM, qEndH, qEndM))
        assertFalse(HydrationReminderManager.isInQuietHours(12, 59, qStartH, qStartM, qEndH, qEndM))
    }

    @Test
    fun rebuildSlots_generatesExpectedTimes() {
        HydrationReminderManager.setStartTime(context, 9, 0)
        HydrationReminderManager.setEndTime(context, 15, 0)
        HydrationReminderManager.setIntervalMinutes(context, 120) // 2 hours
        HydrationReminderManager.setQuietHoursEnabled(context, false)

        val slots = HydrationReminderManager.rebuildSlots(context)
        // 9:00, 11:00, 13:00, 15:00 -> 4 slots
        assertEquals(4, slots.size)
        assertEquals(9, slots[0].hour)
        assertEquals(0, slots[0].minute)
        assertEquals(11, slots[1].hour)
        assertEquals(13, slots[2].hour)
        assertEquals(15, slots[3].hour)
    }

    @Test
    fun rebuildSlots_filtersOutQuietHours() {
        HydrationReminderManager.setStartTime(context, 8, 0)
        HydrationReminderManager.setEndTime(context, 22, 0)
        HydrationReminderManager.setIntervalMinutes(context, 120) // 8, 10, 12, 14, 16, 18, 20, 22
        HydrationReminderManager.setQuietHoursEnabled(context, true)
        HydrationReminderManager.setQuietStartTime(context, 21, 0)
        HydrationReminderManager.setQuietEndTime(context, 9, 0)

        // 8:00 is in quiet (since quiet is 21:00 to 9:00), 22:00 is in quiet
        // Active slots: 10:00, 12:00, 14:00, 16:00, 18:00, 20:00 -> 6 slots
        val slots = HydrationReminderManager.rebuildSlots(context)
        assertEquals(6, slots.size)
        assertEquals(10, slots[0].hour)
        assertEquals(20, slots[5].hour)
    }

    @Test
    fun preferences_persistAndRetrieveCorrectly() {
        HydrationReminderManager.setNotificationsEnabled(context, false)
        assertFalse(HydrationReminderManager.isNotificationsEnabled(context))

        HydrationReminderManager.setStartTime(context, 7, 30)
        val (sH, sM) = HydrationReminderManager.getStartTime(context)
        assertEquals(7, sH)
        assertEquals(30, sM)

        HydrationReminderManager.setEndTime(context, 23, 15)
        val (eH, eM) = HydrationReminderManager.getEndTime(context)
        assertEquals(23, eH)
        assertEquals(15, eM)

        HydrationReminderManager.setIntervalMinutes(context, 60)
        assertEquals(60, HydrationReminderManager.getIntervalMinutes(context))

        HydrationReminderManager.setRecommendedIntakeMl(context, 350.0)
        assertEquals(350.0, HydrationReminderManager.getRecommendedIntakeMl(context), 0.01)
    }
}
