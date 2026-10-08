package com.andy.fielddogwater.data.local

import android.content.Context
import androidx.room.Database
import androidx.room.Room
import androidx.room.RoomDatabase
import androidx.room.migration.Migration
import androidx.sqlite.db.SupportSQLiteDatabase
import com.andy.fielddogwater.data.local.dao.AwayDogDao
import com.andy.fielddogwater.data.local.dao.UnlockedDogDao
import com.andy.fielddogwater.data.local.dao.UserProfileDao
import com.andy.fielddogwater.data.local.dao.WaterRecordDao
import com.andy.fielddogwater.data.local.entity.AwayDogEntity
import com.andy.fielddogwater.data.local.entity.UnlockedDogEntity
import com.andy.fielddogwater.data.local.entity.UserProfileEntity
import com.andy.fielddogwater.data.local.entity.WaterRecordEntity

@Database(
    entities = [
        UserProfileEntity::class,
        WaterRecordEntity::class,
        UnlockedDogEntity::class,
        AwayDogEntity::class
    ],
    version = 3,
    exportSchema = false
)
abstract class AppDatabase : RoomDatabase() {
    abstract fun userProfileDao(): UserProfileDao
    abstract fun waterRecordDao(): WaterRecordDao
    abstract fun unlockedDogDao(): UnlockedDogDao
    abstract fun awayDogDao(): AwayDogDao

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

        fun getDatabase(context: Context): AppDatabase {
            return INSTANCE ?: synchronized(this) {
                val instance = Room.databaseBuilder(
                    context.applicationContext,
                    AppDatabase::class.java,
                    "field_dog_water_database"
                )
                    .addMigrations(MIGRATION_1_2, MIGRATION_2_3, MIGRATION_1_3)
                    .build()
                INSTANCE = instance
                instance
            }
        }
    }
}
