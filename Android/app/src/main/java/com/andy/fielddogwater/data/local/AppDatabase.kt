package com.andy.fielddogwater.data.local

import android.content.Context
import androidx.room.Database
import androidx.room.Room
import androidx.room.RoomDatabase
import androidx.room.migration.Migration
import androidx.sqlite.db.SupportSQLiteDatabase
import com.andy.fielddogwater.data.local.dao.AwayDogDao
import com.andy.fielddogwater.data.local.dao.CustomDrinkDao
import com.andy.fielddogwater.data.local.dao.UnlockedDogDao
import com.andy.fielddogwater.data.local.dao.UserAchievementDao
import com.andy.fielddogwater.data.local.dao.UserChallengeProgressDao
import com.andy.fielddogwater.data.local.dao.UserProfileDao
import com.andy.fielddogwater.data.local.dao.WaterRecordDao
import com.andy.fielddogwater.data.local.entity.AwayDogEntity
import com.andy.fielddogwater.data.local.entity.CustomDrinkEntity
import com.andy.fielddogwater.data.local.entity.UnlockedDogEntity
import com.andy.fielddogwater.data.local.entity.UserAchievementEntity
import com.andy.fielddogwater.data.local.entity.UserChallengeProgressEntity
import com.andy.fielddogwater.data.local.entity.UserProfileEntity
import com.andy.fielddogwater.data.local.entity.WaterRecordEntity

@Database(
    entities = [
        UserProfileEntity::class,
        WaterRecordEntity::class,
        UnlockedDogEntity::class,
        AwayDogEntity::class,
        CustomDrinkEntity::class,
        UserAchievementEntity::class,
        UserChallengeProgressEntity::class
    ],
    version = 4,
    exportSchema = false
)
abstract class AppDatabase : RoomDatabase() {
    abstract fun userProfileDao(): UserProfileDao
    abstract fun waterRecordDao(): WaterRecordDao
    abstract fun unlockedDogDao(): UnlockedDogDao
    abstract fun awayDogDao(): AwayDogDao
    abstract fun customDrinkDao(): CustomDrinkDao
    abstract fun userAchievementDao(): UserAchievementDao
    abstract fun userChallengeProgressDao(): UserChallengeProgressDao

    companion object {
        @Volatile
        private var INSTANCE: AppDatabase? = null

        val MIGRATION_1_2 = object : Migration(1, 2) {
            override fun migrate(db: SupportSQLiteDatabase) {
                db.execSQL("ALTER TABLE `user_profiles` ADD COLUMN `lastCountedGoalDate` TEXT DEFAULT NULL")
                db.execSQL("ALTER TABLE `user_profiles` ADD COLUMN `pendingEncounterDogId` TEXT DEFAULT NULL")
            }
        }

        val MIGRATION_2_3 = object : Migration(2, 3) {
            override fun migrate(db: SupportSQLiteDatabase) {
                db.execSQL("ALTER TABLE `user_profiles` ADD COLUMN `lastDogPenaltyDate` TEXT DEFAULT NULL")
                db.execSQL("ALTER TABLE `user_profiles` ADD COLUMN `penaltyWindowsApplied` INTEGER NOT NULL DEFAULT 0")
                db.execSQL("CREATE TABLE IF NOT EXISTS `away_dogs` (`dogId` TEXT NOT NULL, `awayAt` INTEGER NOT NULL, PRIMARY KEY(`dogId`))")
            }
        }

        val MIGRATION_1_3 = object : Migration(1, 3) {
            override fun migrate(db: SupportSQLiteDatabase) {
                db.execSQL("ALTER TABLE `user_profiles` ADD COLUMN `lastCountedGoalDate` TEXT DEFAULT NULL")
                db.execSQL("ALTER TABLE `user_profiles` ADD COLUMN `pendingEncounterDogId` TEXT DEFAULT NULL")
                db.execSQL("ALTER TABLE `user_profiles` ADD COLUMN `lastDogPenaltyDate` TEXT DEFAULT NULL")
                db.execSQL("ALTER TABLE `user_profiles` ADD COLUMN `penaltyWindowsApplied` INTEGER NOT NULL DEFAULT 0")
                db.execSQL("CREATE TABLE IF NOT EXISTS `away_dogs` (`dogId` TEXT NOT NULL, `awayAt` INTEGER NOT NULL, PRIMARY KEY(`dogId`))")
            }
        }

        val MIGRATION_3_4 = object : Migration(3, 4) {
            override fun migrate(db: SupportSQLiteDatabase) {
                // 1. user_profiles additions
                db.execSQL("ALTER TABLE `user_profiles` ADD COLUMN `selectedFieldId` TEXT NOT NULL DEFAULT 'field_morning_paddy'")
                db.execSQL("ALTER TABLE `user_profiles` ADD COLUMN `currentStreak` INTEGER NOT NULL DEFAULT 0")
                db.execSQL("ALTER TABLE `user_profiles` ADD COLUMN `longestStreak` INTEGER NOT NULL DEFAULT 0")
                db.execSQL("ALTER TABLE `user_profiles` ADD COLUMN `lastHydrationDate` INTEGER DEFAULT NULL")
                db.execSQL("ALTER TABLE `user_profiles` ADD COLUMN `notificationsEnabled` INTEGER NOT NULL DEFAULT 1")
                db.execSQL("ALTER TABLE `user_profiles` ADD COLUMN `volumeUnit` TEXT NOT NULL DEFAULT 'ml'")
                db.execSQL("ALTER TABLE `user_profiles` ADD COLUMN `weightUnit` TEXT NOT NULL DEFAULT 'kg'")
                db.execSQL("ALTER TABLE `user_profiles` ADD COLUMN `biologicalSex` TEXT DEFAULT NULL")
                db.execSQL("ALTER TABLE `user_profiles` ADD COLUMN `totalGoalDays` INTEGER NOT NULL DEFAULT 0")
                db.execSQL("ALTER TABLE `user_profiles` ADD COLUMN `dogUnlockProgress` INTEGER NOT NULL DEFAULT 0")
                db.execSQL("ALTER TABLE `user_profiles` ADD COLUMN `countedGoalDatesJson` TEXT NOT NULL DEFAULT '[]'")
                db.execSQL("ALTER TABLE `user_profiles` ADD COLUMN `retroactiveDatesJson` TEXT NOT NULL DEFAULT '[]'")

                // 2. water_records additions
                db.execSQL("ALTER TABLE `water_records` ADD COLUMN `drinkName` TEXT DEFAULT NULL")
                db.execSQL("ALTER TABLE `water_records` ADD COLUMN `drinkIcon` TEXT DEFAULT NULL")
                db.execSQL("ALTER TABLE `water_records` ADD COLUMN `hydrationFactor` REAL NOT NULL DEFAULT 1.0")

                // 3. custom_drinks table
                db.execSQL(
                    """
                    CREATE TABLE IF NOT EXISTS `custom_drinks` (
                        `id` TEXT NOT NULL,
                        `name` TEXT NOT NULL,
                        `icon` TEXT NOT NULL,
                        `category` TEXT NOT NULL,
                        `hydrationCoefficient` REAL NOT NULL,
                        `createdAt` INTEGER NOT NULL,
                        PRIMARY KEY(`id`)
                    )
                    """.trimIndent()
                )

                // 4. user_achievements table
                db.execSQL(
                    """
                    CREATE TABLE IF NOT EXISTS `user_achievements` (
                        `id` TEXT NOT NULL,
                        `achievementId` TEXT NOT NULL,
                        `unlockedAt` INTEGER NOT NULL,
                        PRIMARY KEY(`id`)
                    )
                    """.trimIndent()
                )

                // 5. user_challenge_progress table
                db.execSQL(
                    """
                    CREATE TABLE IF NOT EXISTS `user_challenge_progress` (
                        `id` TEXT NOT NULL,
                        `challengeId` TEXT NOT NULL,
                        `startDate` INTEGER NOT NULL,
                        `currentDay` INTEGER NOT NULL,
                        `isCompleted` INTEGER NOT NULL DEFAULT 0,
                        `completedDate` INTEGER DEFAULT NULL,
                        PRIMARY KEY(`id`)
                    )
                    """.trimIndent()
                )
            }
        }

        val MIGRATION_1_4 = object : Migration(1, 4) {
            override fun migrate(db: SupportSQLiteDatabase) {
                MIGRATION_1_3.migrate(db)
                MIGRATION_3_4.migrate(db)
            }
        }

        val MIGRATION_2_4 = object : Migration(2, 4) {
            override fun migrate(db: SupportSQLiteDatabase) {
                MIGRATION_2_3.migrate(db)
                MIGRATION_3_4.migrate(db)
            }
        }

        fun getDatabase(context: Context): AppDatabase {
            return INSTANCE ?: synchronized(this) {
                val instance = Room.databaseBuilder(
                    context.applicationContext,
                    AppDatabase::class.java,
                    "field_dog_water_database"
                )
                    .addMigrations(
                        MIGRATION_1_2,
                        MIGRATION_2_3,
                        MIGRATION_1_3,
                        MIGRATION_3_4,
                        MIGRATION_1_4,
                        MIGRATION_2_4
                    )
                    .build()
                INSTANCE = instance
                instance
            }
        }
    }
}
