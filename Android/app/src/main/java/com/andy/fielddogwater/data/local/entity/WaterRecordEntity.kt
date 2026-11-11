package com.andy.fielddogwater.data.local.entity

import androidx.room.Entity
import androidx.room.PrimaryKey
import java.util.UUID

@Entity(tableName = "water_records")
data class WaterRecordEntity(
    @PrimaryKey
    val id: String = UUID.randomUUID().toString(),
    val amountMl: Double,
    val timestamp: Long = System.currentTimeMillis(),
    val drinkTypeId: String = "water",
    val hydrationAmountMl: Double = amountMl,
    val note: String? = null,
    val drinkName: String? = null,
    val drinkIcon: String? = null,
    val hydrationFactor: Double = 1.0
)
