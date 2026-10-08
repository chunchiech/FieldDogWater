package com.andy.fielddogwater.domain.calculator

import androidx.annotation.StringRes
import com.andy.fielddogwater.R
import com.andy.fielddogwater.domain.model.ActivityLevel
import kotlin.math.round

object HydrationCalculator {
    const val DEFAULT_DAILY_GOAL_ML = 2000.0
    const val DEFAULT_WEIGHT_KG = 60.0
    val DEFAULT_ACTIVITY_LEVEL = ActivityLevel.MODERATE

    const val MEDICAL_DISCLAIMER =
        "此飲水目標估算僅供日常健康與習慣養成參考，不構成任何醫療診斷建議。若有特殊生理狀況或臨床醫囑，請遵循專業醫療人員指示。"

    /**
     * Localized medical disclaimer resource id. Resolve with stringResource(...) or
     * Context.getString(...) in the UI layer. Kept alongside the legacy String
     * constant so callers that still expect a String (e.g. OnboardingScreen) keep
     * compiling until they are wired up.
     */
    @StringRes val MEDICAL_DISCLAIMER_RES: Int = R.string.hydration_medical_disclaimer

    fun estimateDailyGoal(weightKg: Double, activityLevel: ActivityLevel): Double {
        val clampedWeight = weightKg.coerceIn(20.0, 300.0)
        val total = clampedWeight * activityLevel.factorMlPerKg
        val rounded = round(total / 50.0) * 50.0
        return rounded.coerceIn(1000.0, 5000.0)
    }

    fun calculateExactGoal(weightKg: Double, activityLevel: ActivityLevel): Double {
        val clampedWeight = weightKg.coerceIn(20.0, 300.0)
        return clampedWeight * activityLevel.factorMlPerKg
    }
}
