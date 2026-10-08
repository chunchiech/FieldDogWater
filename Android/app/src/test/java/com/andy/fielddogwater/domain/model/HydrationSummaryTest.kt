package com.andy.fielddogwater.domain.model

import com.andy.fielddogwater.data.local.entity.WaterRecordEntity
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class HydrationSummaryTest {

    @Test
    fun testEmptyRecordsProducesZeroProgress() {
        val summary = HydrationSummary.calculate(2000.0, emptyList())
        assertEquals(2000.0, summary.dailyGoalMl, 0.001)
        assertEquals(0.0, summary.totalIntakeMl, 0.001)
        assertEquals(0.0, summary.effectiveHydrationMl, 0.001)
        assertEquals(0.0f, summary.progress, 0.001f)
        assertEquals(0, summary.percentageInt)
        assertFalse(summary.isGoalReached)
        assertEquals(2000.0, summary.remainingMl, 0.001)
    }

    @Test
    fun testPartialHydrationProgressCalculation() {
        val records = listOf(
            WaterRecordEntity(amountMl = 250.0, hydrationAmountMl = 250.0, drinkTypeId = "water"),
            WaterRecordEntity(amountMl = 350.0, hydrationAmountMl = 332.5, drinkTypeId = "tea") // 350 * 0.95
        )
        val summary = HydrationSummary.calculate(2000.0, records)
        assertEquals(600.0, summary.totalIntakeMl, 0.001)
        assertEquals(582.5, summary.effectiveHydrationMl, 0.001)
        assertEquals(29, summary.percentageInt)
        assertFalse(summary.isGoalReached)
        assertEquals(1417.5, summary.remainingMl, 0.001)
    }

    @Test
    fun testExactGoalReached() {
        val records = listOf(
            WaterRecordEntity(amountMl = 1000.0, hydrationAmountMl = 1000.0),
            WaterRecordEntity(amountMl = 1000.0, hydrationAmountMl = 1000.0)
        )
        val summary = HydrationSummary.calculate(2000.0, records)
        assertEquals(1.0f, summary.progress, 0.001f)
        assertEquals(100, summary.percentageInt)
        assertTrue(summary.isGoalReached)
        assertEquals(0.0, summary.remainingMl, 0.001)
    }

    @Test
    fun testOverachievedGoal() {
        val records = listOf(
            WaterRecordEntity(amountMl = 1500.0, hydrationAmountMl = 1500.0),
            WaterRecordEntity(amountMl = 1000.0, hydrationAmountMl = 1000.0)
        )
        val summary = HydrationSummary.calculate(2000.0, records)
        assertEquals(1.25f, summary.progress, 0.001f)
        assertEquals(125, summary.percentageInt)
        assertTrue(summary.isGoalReached)
        assertEquals(0.0, summary.remainingMl, 0.001)
    }
}
