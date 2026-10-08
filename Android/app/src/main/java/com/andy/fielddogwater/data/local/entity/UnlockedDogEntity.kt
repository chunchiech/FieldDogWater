package com.andy.fielddogwater.data.local.entity

import androidx.room.Entity
import androidx.room.PrimaryKey

@Entity(tableName = "unlocked_dogs")
data class UnlockedDogEntity(
    @PrimaryKey
    val dogId: String,
    val unlockedAt: Long = System.currentTimeMillis()
)
