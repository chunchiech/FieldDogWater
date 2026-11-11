package com.andy.fielddogwater.data.local.entity

import androidx.room.Entity
import androidx.room.PrimaryKey
import java.util.UUID

@Entity(tableName = "custom_drinks")
data class CustomDrinkEntity(
    @PrimaryKey
    val id: String = UUID.randomUUID().toString(),
    val name: String,
    val icon: String = "cup.and.saucer.fill",
    val category: String = "Custom",
    val hydrationCoefficient: Double = 1.0,
    val createdAt: Long = System.currentTimeMillis()
)
