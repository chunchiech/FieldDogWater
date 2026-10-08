package com.andy.fielddogwater.data.local.entity

import androidx.room.Entity
import androidx.room.PrimaryKey

@Entity(tableName = "away_dogs")
data class AwayDogEntity(
    @PrimaryKey
    val dogId: String,
    val awayAt: Long = System.currentTimeMillis()
)
