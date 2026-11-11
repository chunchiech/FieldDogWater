package com.andy.fielddogwater.domain.model

import androidx.annotation.StringRes
import com.andy.fielddogwater.R
import kotlin.math.round

enum class VolumeUnit(
    val id: String,
    val symbol: String,
    @param:StringRes val displayNameRes: Int,
    val englishDisplayName: String
) {
    ML("ml", "ml", R.string.unit_ml_name, "Milliliters (ml)"),
    FL_OZ("flOz", "fl oz", R.string.unit_floz_name, "Fluid Ounces (fl oz)");

    fun fromMl(ml: Double): Double {
        return when (this) {
            ML -> ml
            FL_OZ -> ml * ML_TO_FL_OZ_FACTOR
        }
    }

    fun toMl(value: Double): Double {
        return when (this) {
            ML -> value
            FL_OZ -> value * FL_OZ_TO_ML_FACTOR
        }
    }

    fun format(ml: Double, includeUnit: Boolean = true): String {
        val value = fromMl(ml)
        val numStr = round(value).toInt().toString()
        return if (includeUnit) "$numStr $symbol" else numStr
    }

    companion object {
        const val ML_TO_FL_OZ_FACTOR = 1.0 / 29.5735
        const val FL_OZ_TO_ML_FACTOR = 29.5735

        fun fromId(id: String): VolumeUnit {
            return entries.find { it.id.equals(id, ignoreCase = true) } ?: ML
        }
    }
}

enum class WeightUnit(
    val id: String,
    val symbol: String,
    @param:StringRes val displayNameRes: Int,
    val englishDisplayName: String
) {
    KG("kg", "kg", R.string.unit_kg_name, "kg"),
    LBS("lbs", "lbs", R.string.unit_lbs_name, "lbs");

    fun toKg(value: Double): Double {
        return when (this) {
            KG -> value
            LBS -> value * LBS_TO_KG_FACTOR
        }
    }

    fun fromKg(kg: Double): Double {
        return when (this) {
            KG -> kg
            LBS -> kg * KG_TO_LBS_FACTOR
        }
    }

    fun format(kg: Double, includeUnit: Boolean = true): String {
        val value = fromKg(kg)
        val numStr = round(value).toInt().toString()
        return if (includeUnit) "$numStr $symbol" else numStr
    }

    companion object {
        const val KG_TO_LBS_FACTOR = 2.20462
        const val LBS_TO_KG_FACTOR = 1.0 / 2.20462

        fun fromId(id: String): WeightUnit {
            return entries.find { it.id.equals(id, ignoreCase = true) } ?: KG
        }
    }
}
