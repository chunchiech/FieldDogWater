package com.andy.fielddogwater.domain.calculator

import com.andy.fielddogwater.data.local.entity.WaterRecordEntity
import com.andy.fielddogwater.domain.model.ActivityLevel
import com.andy.fielddogwater.domain.model.HydrationSummary
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class HydrationRuleConsistencyTest {

    @Test
    fun testHydrationGoalClampedBetween1000And5000() {
        // Very low weight -> clamped to 1000ml
        val lowGoal = HydrationCalculator.estimateDailyGoal(20.0, ActivityLevel.SEDENTARY)
        assertEquals(1000.0, lowGoal, 0.001)

        // Extremely high weight -> clamped to 5000ml
        val highGoal = HydrationCalculator.estimateDailyGoal(300.0, ActivityLevel.VERY_ACTIVE)
        assertEquals(5000.0, highGoal, 0.001)
    }

    @Test
    fun testHydrationGoalRoundedToNearest50Ml() {
        // 60kg * 35 ml/kg = 2100 -> exactly 2100
        val goal60 = HydrationCalculator.estimateDailyGoal(60.0, ActivityLevel.MODERATE)
        assertEquals(2100.0, goal60, 0.001)

        // 70kg * 30 ml/kg = 2100 -> exactly 2100
        val goal70 = HydrationCalculator.estimateDailyGoal(70.0, ActivityLevel.SEDENTARY)
        assertEquals(2100.0, goal70, 0.001)

        // 72kg * 40 ml/kg = 2880 -> rounds to 2900
        val goal72 = HydrationCalculator.estimateDailyGoal(72.0, ActivityLevel.VERY_ACTIVE)
        assertEquals(2900.0, goal72, 0.001)
    }

    @Test
    fun testHydrationSummaryNoDoubleFactorCalculation() {
        // Create 2 records with pre-applied hydration coefficients
        // 500ml water (factor 1.0 -> 500ml hydration)
        val waterRecord = WaterRecordEntity(
            id = "w1",
            amountMl = 500.0,
            drinkTypeId = "water",
            hydrationAmountMl = 500.0
        )
        // 500ml coffee (factor 0.8 -> 400ml hydration)
        val coffeeRecord = WaterRecordEntity(
            id = "c1",
            amountMl = 500.0,
            drinkTypeId = "coffee",
            hydrationAmountMl = 400.0
        )

        val summary = HydrationSummary.calculate(
            dailyGoalMl = 2000.0,
            records = listOf(waterRecord, coffeeRecord)
        )

        // Total intake is raw volume (1000ml)
        assertEquals(1000.0, summary.totalIntakeMl, 0.001)

        // Effective hydration is sum of precalculated hydrationAmountMl (900ml)
        // Must NOT multiply again
        assertEquals(900.0, summary.effectiveHydrationMl, 0.001)

        // Progress = 900 / 2000 = 0.45
        assertEquals(0.45f, summary.progress, 0.001f)
        assertEquals(45, summary.percentageInt)
        assertFalse(summary.isGoalReached)
        assertEquals(1100.0, summary.remainingMl, 0.001)
    }

    @Test
    fun testGoalReachedThreshold() {
        val r1 = WaterRecordEntity(
            id = "r1",
            amountMl = 1500.0,
            hydrationAmountMl = 1500.0
        )
        val r2 = WaterRecordEntity(
            id = "r2",
            amountMl = 500.0,
            hydrationAmountMl = 500.0
        )

        // Exact match
        val summaryExact = HydrationSummary.calculate(2000.0, listOf(r1, r2))
        assertTrue(summaryExact.isGoalReached)
        assertEquals(0.0, summaryExact.remainingMl, 0.001)
        assertEquals(1.0f, summaryExact.progress, 0.001f)
        assertEquals(100, summaryExact.percentageInt)

        // Exceeded match
        val r3 = WaterRecordEntity(
            id = "r3",
            amountMl = 200.0,
            hydrationAmountMl = 200.0
        )
        val summaryExceeded = HydrationSummary.calculate(2000.0, listOf(r1, r2, r3))
        assertTrue(summaryExceeded.isGoalReached)
        assertEquals(0.0, summaryExceeded.remainingMl, 0.001)
        assertEquals(1.1f, summaryExceeded.progress, 0.001f)
        assertEquals(110, summaryExceeded.percentageInt)
    }

    @Test
    fun testZeroOrNegativeGoalDefaultsTo2000() {
        val summary = HydrationSummary.calculate(0.0, emptyList())
        assertEquals(2000.0, summary.dailyGoalMl, 0.001)
    }
}
