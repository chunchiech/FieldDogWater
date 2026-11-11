package com.andy.fielddogwater.data.local.entity

import androidx.room.Entity
import androidx.room.PrimaryKey
import java.util.UUID

@Entity(tableName = "user_challenge_progress")
data class UserChallengeProgressEntity(
    @PrimaryKey
    val id: String = UUID.randomUUID().toString(),
    val challengeId: String,
    val startDate: Long = System.currentTimeMillis(),
    val currentDay: Int = 1,
    val isCompleted: Boolean = false,
    val completedDate: Long? = null
)
