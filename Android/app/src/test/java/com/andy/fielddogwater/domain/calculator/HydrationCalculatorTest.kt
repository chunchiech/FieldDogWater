package com.andy.fielddogwater.domain.calculator

import com.andy.fielddogwater.domain.model.ActivityLevel
import org.junit.Assert.assertEquals
import org.junit.Test

class HydrationCalculatorTest {

    @Test
    fun testDefaultHydrationGoalEstimation() {
        // 60kg * 35 (moderate) = 2100 ml
        val goal = HydrationCalculator.estimateDailyGoal(60.0, ActivityLevel.MODERATE)
        assertEquals(2100.0, goal, 0.001)
    }

    @Test
    fun testSedentaryHydrationGoalEstimation() {
        // 60kg * 30 (sedentary) = 1800 ml
        val goal = HydrationCalculator.estimateDailyGoal(60.0, ActivityLevel.SEDENTARY)
        assertEquals(1800.0, goal, 0.001)
    }

    @Test
    fun testVeryActiveHydrationGoalEstimation() {
        // 60kg * 40 (veryActive) = 2400 ml
        val goal = HydrationCalculator.estimateDailyGoal(60.0, ActivityLevel.VERY_ACTIVE)
        assertEquals(2400.0, goal, 0.001)
    }

    @Test
    fun testMinClampingBoundary() {
        // Extremely low weight should clamp to min 1000 ml
        val goal = HydrationCalculator.estimateDailyGoal(10.0, ActivityLevel.SEDENTARY)
        assertEquals(1000.0, goal, 0.001)
    }

    @Test
    fun testMaxClampingBoundary() {
        // Extremely high weight should clamp to max 5000 ml
        val goal = HydrationCalculator.estimateDailyGoal(400.0, ActivityLevel.VERY_ACTIVE)
        assertEquals(5000.0, goal, 0.001)
    }

    @Test
    fun testRoundingToNearestFifty() {
        // 53kg * 35 = 1855 -> rounded to 1850 ml
        val goal = HydrationCalculator.estimateDailyGoal(53.0, ActivityLevel.MODERATE)
        assertEquals(1850.0, goal, 0.001)
    }
}
