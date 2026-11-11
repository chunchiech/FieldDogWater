package com.andy.fielddogwater.data.local.entity

import androidx.room.Entity
import androidx.room.PrimaryKey
import java.util.UUID

@Entity(tableName = "user_achievements")
data class UserAchievementEntity(
    @PrimaryKey
    val id: String = UUID.randomUUID().toString(),
    val achievementId: String,
    val unlockedAt: Long = System.currentTimeMillis()
)
