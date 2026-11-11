package com.andy.fielddogwater.data

import android.content.Context
import androidx.room.Room
import androidx.sqlite.db.SupportSQLiteDatabase
import androidx.sqlite.db.framework.FrameworkSQLiteOpenHelperFactory
import androidx.test.core.app.ApplicationProvider
import com.andy.fielddogwater.data.local.AppDatabase
import com.andy.fielddogwater.data.local.entity.AwayDogEntity
import com.andy.fielddogwater.data.local.entity.CustomDrinkEntity
import com.andy.fielddogwater.data.local.entity.UserAchievementEntity
import com.andy.fielddogwater.data.local.entity.UserChallengeProgressEntity
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class RoomMigrationTest {

    private lateinit var context: Context
    private val dbName = "migration_test.db"

    @Before
    fun setUp() {
        context = ApplicationProvider.getApplicationContext()
        context.deleteDatabase(dbName)
    }

    @After
    fun tearDown() {
        context.deleteDatabase(dbName)
    }

    private fun createV1Database(): SupportSQLiteDatabase {
        val helperFactory = FrameworkSQLiteOpenHelperFactory()
        val config = androidx.sqlite.db.SupportSQLiteOpenHelper.Configuration.builder(context)
            .name(dbName)
            .callback(object : androidx.sqlite.db.SupportSQLiteOpenHelper.Callback(1) {
                override fun onCreate(db: SupportSQLiteDatabase) {
                    // Create Schema V1
                    db.execSQL(
                        """
                        CREATE TABLE IF NOT EXISTS `user_profiles` (
                            `id` TEXT NOT NULL PRIMARY KEY,
                            `dailyGoalMl` REAL NOT NULL,
                            `weightKg` REAL NOT NULL,
                            `activityLevel` TEXT NOT NULL,
                            `onboardingCompleted` INTEGER NOT NULL,
                            `selectedDogId` TEXT NOT NULL,
                            `createdAt` INTEGER NOT NULL
                        )
                        """.trimIndent()
                    )
                    db.execSQL(
                        """
                        CREATE TABLE IF NOT EXISTS `water_records` (
                            `id` TEXT NOT NULL PRIMARY KEY,
                            `amountMl` REAL NOT NULL,
                            `timestamp` INTEGER NOT NULL,
                            `drinkTypeId` TEXT NOT NULL,
                            `hydrationAmountMl` REAL NOT NULL,
                            `note` TEXT
                        )
                        """.trimIndent()
                    )
                    db.execSQL(
                        """
                        CREATE TABLE IF NOT EXISTS `unlocked_dogs` (
                            `dogId` TEXT NOT NULL PRIMARY KEY,
                            `unlockedAt` INTEGER NOT NULL
                        )
                        """.trimIndent()
                    )
                }

                override fun onUpgrade(db: SupportSQLiteDatabase, oldVersion: Int, newVersion: Int) {}
            })
            .build()

        val helper = helperFactory.create(config)
        val db = helper.writableDatabase

        // Seed V1 data
        db.execSQL(
            """
            INSERT INTO `user_profiles` (`id`, `dailyGoalMl`, `weightKg`, `activityLevel`, `onboardingCompleted`, `selectedDogId`, `createdAt`)
            VALUES ('default_user_profile', 2200.0, 65.0, 'active', 1, 'dog_white', 100000)
            """.trimIndent()
        )
        db.execSQL(
            """
            INSERT INTO `water_records` (`id`, `amountMl`, `timestamp`, `drinkTypeId`, `hydrationAmountMl`, `note`)
            VALUES ('rec_1', 300.0, 100010, 'water', 300.0, 'Morning glass')
            """.trimIndent()
        )
        db.execSQL(
            """
            INSERT INTO `unlocked_dogs` (`dogId`, `unlockedAt`)
            VALUES ('dog_white', 100020)
            """.trimIndent()
        )
        db.execSQL(
            """
            INSERT INTO `unlocked_dogs` (`dogId`, `unlockedAt`)
            VALUES ('dog_yellow', 100030)
            """.trimIndent()
        )

        return db
    }

    @Test
    fun testMigration1To2PreservesDataAndAddsColumns() {
        val db = createV1Database()

        // Apply Migration 1 -> 2
        AppDatabase.MIGRATION_1_2.migrate(db)

        // Verify columns added in user_profiles
        val cursor = db.query("SELECT id, dailyGoalMl, lastCountedGoalDate, pendingEncounterDogId FROM user_profiles WHERE id = 'default_user_profile'")
        assertTrue(cursor.moveToFirst())
        assertEquals("default_user_profile", cursor.getString(0))
        assertEquals(2200.0, cursor.getDouble(1), 0.001)
        assertTrue(cursor.isNull(2))
        assertTrue(cursor.isNull(3))
        cursor.close()

        // Verify existing water_records and unlocked_dogs intact
        val waterCursor = db.query("SELECT count(*) FROM water_records")
        assertTrue(waterCursor.moveToFirst())
        assertEquals(1, waterCursor.getInt(0))
        waterCursor.close()

        val dogCursor = db.query("SELECT count(*) FROM unlocked_dogs")
        assertTrue(dogCursor.moveToFirst())
        assertEquals(2, dogCursor.getInt(0))
        dogCursor.close()

        db.close()
    }

    @Test
    fun testMigration2To3PreservesDataAndAddsAwayDogs() {
        val db = createV1Database()
        AppDatabase.MIGRATION_1_2.migrate(db)

        // Seed v2 values
        db.execSQL("UPDATE user_profiles SET lastCountedGoalDate = '2026-08-15', pendingEncounterDogId = 'dog_black' WHERE id = 'default_user_profile'")

        // Apply Migration 2 -> 3
        AppDatabase.MIGRATION_2_3.migrate(db)

        // Verify user_profiles columns added
        val cursor = db.query("SELECT id, lastCountedGoalDate, pendingEncounterDogId, lastDogPenaltyDate, penaltyWindowsApplied FROM user_profiles WHERE id = 'default_user_profile'")
        assertTrue(cursor.moveToFirst())
        assertEquals("2026-08-15", cursor.getString(1))
        assertEquals("dog_black", cursor.getString(2))
        assertTrue(cursor.isNull(3)) // lastDogPenaltyDate is null
        assertEquals(0, cursor.getInt(4)) // penaltyWindowsApplied defaults to 0
        cursor.close()

        // Verify away_dogs table created and functional
        db.execSQL("INSERT INTO `away_dogs` (`dogId`, `awayAt`) VALUES ('dog_black', 200000)")
        val awayCursor = db.query("SELECT dogId, awayAt FROM away_dogs WHERE dogId = 'dog_black'")
        assertTrue(awayCursor.moveToFirst())
        assertEquals("dog_black", awayCursor.getString(0))
        assertEquals(200000L, awayCursor.getLong(1))
        awayCursor.close()

        db.close()
    }

    @Test
    fun testDirectMigration1To3PreservesData() {
        val db = createV1Database()

        // Apply Direct Migration 1 -> 3
        AppDatabase.MIGRATION_1_3.migrate(db)

        // Verify user_profiles has all v3 columns
        val cursor = db.query("SELECT id, dailyGoalMl, lastCountedGoalDate, pendingEncounterDogId, lastDogPenaltyDate, penaltyWindowsApplied FROM user_profiles WHERE id = 'default_user_profile'")
        assertTrue(cursor.moveToFirst())
        assertEquals("default_user_profile", cursor.getString(0))
        assertEquals(2200.0, cursor.getDouble(1), 0.001)
        assertTrue(cursor.isNull(2))
        assertTrue(cursor.isNull(3))
        assertTrue(cursor.isNull(4))
        assertEquals(0, cursor.getInt(5))
        cursor.close()

        // Verify away_dogs table is created
        db.execSQL("INSERT INTO `away_dogs` (`dogId`, `awayAt`) VALUES ('dog_spotted', 300000)")
        val awayCursor = db.query("SELECT dogId FROM away_dogs WHERE dogId = 'dog_spotted'")
        assertTrue(awayCursor.moveToFirst())
        assertEquals("dog_spotted", awayCursor.getString(0))
        awayCursor.close()

        db.close()
    }

    @Test
    fun testMigration3To4PreservesDataAndAddsNewColumnsAndTables() {
        val db = createV1Database()
        AppDatabase.MIGRATION_1_3.migrate(db)

        // Apply Migration 3 -> 4
        AppDatabase.MIGRATION_3_4.migrate(db)

        // 1. Verify user_profiles expanded columns
        val profileCursor = db.query(
            "SELECT selectedFieldId, currentStreak, longestStreak, notificationsEnabled, volumeUnit, weightUnit, totalGoalDays, countedGoalDatesJson FROM user_profiles WHERE id = 'default_user_profile'"
        )
        assertTrue(profileCursor.moveToFirst())
        assertEquals("field_morning_paddy", profileCursor.getString(0))
        assertEquals(0, profileCursor.getInt(1))
        assertEquals(0, profileCursor.getInt(2))
        assertEquals(1, profileCursor.getInt(3))
        assertEquals("ml", profileCursor.getString(4))
        assertEquals("kg", profileCursor.getString(5))
        assertEquals(0, profileCursor.getInt(6))
        assertEquals("[]", profileCursor.getString(7))
        profileCursor.close()

        // 2. Verify water_records expanded columns
        val waterCursor = db.query("SELECT id, hydrationFactor, drinkName, drinkIcon FROM water_records WHERE id = 'rec_1'")
        assertTrue(waterCursor.moveToFirst())
        assertEquals("rec_1", waterCursor.getString(0))
        assertEquals(1.0, waterCursor.getDouble(1), 0.001)
        assertTrue(waterCursor.isNull(2))
        assertTrue(waterCursor.isNull(3))
        waterCursor.close()

        // 3. Verify custom_drinks table works
        db.execSQL("INSERT INTO `custom_drinks` (`id`, `name`, `icon`, `category`, `hydrationCoefficient`, `createdAt`) VALUES ('cd_1', 'My Herbal Tea', 'leaf.fill', 'Herbal', 0.95, 500000)")
        val customCursor = db.query("SELECT id, name, category, hydrationCoefficient FROM custom_drinks WHERE id = 'cd_1'")
        assertTrue(customCursor.moveToFirst())
        assertEquals("cd_1", customCursor.getString(0))
        assertEquals("My Herbal Tea", customCursor.getString(1))
        assertEquals("Herbal", customCursor.getString(2))
        assertEquals(0.95, customCursor.getDouble(3), 0.001)
        customCursor.close()

        // 4. Verify user_achievements table works
        db.execSQL("INSERT INTO `user_achievements` (`id`, `achievementId`, `unlockedAt`) VALUES ('ua_1', 'first_drink', 500010)")
        val achCursor = db.query("SELECT id, achievementId FROM user_achievements WHERE id = 'ua_1'")
        assertTrue(achCursor.moveToFirst())
        assertEquals("ua_1", achCursor.getString(0))
        assertEquals("first_drink", achCursor.getString(1))
        achCursor.close()

        // 5. Verify user_challenge_progress table works
        db.execSQL("INSERT INTO `user_challenge_progress` (`id`, `challengeId`, `startDate`, `currentDay`, `isCompleted`) VALUES ('uc_1', 'morning_habit', 500020, 3, 0)")
        val chalCursor = db.query("SELECT id, challengeId, currentDay, isCompleted FROM user_challenge_progress WHERE id = 'uc_1'")
        assertTrue(chalCursor.moveToFirst())
        assertEquals("uc_1", chalCursor.getString(0))
        assertEquals("morning_habit", chalCursor.getString(1))
        assertEquals(3, chalCursor.getInt(2))
        assertEquals(0, chalCursor.getInt(3))
        chalCursor.close()

        db.close()
    }

    @Test
    fun testDirectMigration1To4PreservesData() {
        val db = createV1Database()

        // Apply Direct Migration 1 -> 4
        AppDatabase.MIGRATION_1_4.migrate(db)

        // Verify user_profiles has all columns from v1 through v4
        val cursor = db.query("SELECT id, dailyGoalMl, selectedFieldId, volumeUnit, totalGoalDays FROM user_profiles WHERE id = 'default_user_profile'")
        assertTrue(cursor.moveToFirst())
        assertEquals("default_user_profile", cursor.getString(0))
        assertEquals(2200.0, cursor.getDouble(1), 0.001)
        assertEquals("field_morning_paddy", cursor.getString(2))
        assertEquals("ml", cursor.getString(3))
        assertEquals(0, cursor.getInt(4))
        cursor.close()

        // Verify tables exist
        val tables = listOf("away_dogs", "custom_drinks", "user_achievements", "user_challenge_progress")
        for (table in tables) {
            val tCursor = db.query("SELECT count(*) FROM $table")
            assertTrue(tCursor.moveToFirst())
            assertEquals(0, tCursor.getInt(0))
            tCursor.close()
        }

        db.close()
    }

    @Test
    fun testDirectMigration2To4PreservesData() {
        val db = createV1Database()
        AppDatabase.MIGRATION_1_2.migrate(db)

        // Apply Direct Migration 2 -> 4
        AppDatabase.MIGRATION_2_4.migrate(db)

        // Verify user_profiles
        val cursor = db.query("SELECT id, dailyGoalMl, selectedFieldId FROM user_profiles WHERE id = 'default_user_profile'")
        assertTrue(cursor.moveToFirst())
        assertEquals("default_user_profile", cursor.getString(0))
        assertEquals(2200.0, cursor.getDouble(1), 0.001)
        assertEquals("field_morning_paddy", cursor.getString(2))
        cursor.close()

        db.close()
    }

    @Test
    fun testRoomDatabaseBuilderWithAllMigrationsWorksEndToEnd() {
        // First create v1 db on disk
        val rawDb = createV1Database()
        rawDb.close()

        // Now open with Room using all migrations up to v4 (without destructive fallback)
        val roomDb = Room.databaseBuilder(context, AppDatabase::class.java, dbName)
            .addMigrations(
                AppDatabase.MIGRATION_1_2,
                AppDatabase.MIGRATION_2_3,
                AppDatabase.MIGRATION_1_3,
                AppDatabase.MIGRATION_3_4,
                AppDatabase.MIGRATION_1_4,
                AppDatabase.MIGRATION_2_4
            )
            .allowMainThreadQueries()
            .build()

        // Query through DAOs
        val profile = roomDb.userProfileDao().getProfile()
        assertNotNull(profile)
        assertEquals(2200.0, profile!!.dailyGoalMl, 0.001)
        assertEquals(65.0, profile.weightKg, 0.001)
        assertEquals("active", profile.activityLevel)
        assertTrue(profile.onboardingCompleted)
        assertEquals("dog_white", profile.selectedDogId)
        assertEquals("field_morning_paddy", profile.selectedFieldId)
        assertEquals("ml", profile.volumeUnit)
        assertEquals("kg", profile.weightUnit)
        assertEquals(0, profile.totalGoalDays)

        // Verify water record
        val records = roomDb.waterRecordDao().getRecordsBetweenSync(0, Long.MAX_VALUE)
        assertEquals(1, records.size)
        assertEquals("rec_1", records[0].id)
        assertEquals(300.0, records[0].amountMl, 0.001)
        assertEquals(1.0, records[0].hydrationFactor, 0.001)

        // Verify unlocked dogs
        val unlockedIds = roomDb.unlockedDogDao().getAllUnlockedDogIdsSync()
        assertEquals(2, unlockedIds.size)
        assertTrue(unlockedIds.contains("dog_white"))
        assertTrue(unlockedIds.contains("dog_yellow"))

        // Verify custom drinks DAO
        assertEquals(0, roomDb.customDrinkDao().getAllCustomDrinksSync().size)
        roomDb.customDrinkDao().insertCustomDrink(CustomDrinkEntity("cd_test", "Oolong", "leaf.fill", "Tea", 0.95))
        assertEquals(1, roomDb.customDrinkDao().getAllCustomDrinksSync().size)

        // Verify achievements DAO
        assertEquals(0, roomDb.userAchievementDao().getAllAchievementsSync().size)
        roomDb.userAchievementDao().unlockAchievement(UserAchievementEntity("ach_test", "drink_1"))
        assertEquals(1, roomDb.userAchievementDao().getAllAchievementsSync().size)
        assertTrue(roomDb.userAchievementDao().isAchievementUnlockedSync("drink_1"))

        // Verify challenge progress DAO
        assertNull(roomDb.userChallengeProgressDao().getProgressByChallengeIdSync("chal_1"))
        roomDb.userChallengeProgressDao().upsertProgress(UserChallengeProgressEntity("cp_test", "chal_1", 100000L, 2, false))
        val savedChal = roomDb.userChallengeProgressDao().getProgressByChallengeIdSync("chal_1")
        assertNotNull(savedChal)
        assertEquals(2, savedChal!!.currentDay)

        roomDb.close()
    }

    private fun createV3Database(): SupportSQLiteDatabase {
        val helperFactory = FrameworkSQLiteOpenHelperFactory()
        val config = androidx.sqlite.db.SupportSQLiteOpenHelper.Configuration.builder(context)
            .name(dbName)
            .callback(object : androidx.sqlite.db.SupportSQLiteOpenHelper.Callback(3) {
                override fun onCreate(db: SupportSQLiteDatabase) {
                    db.execSQL(
                        """
                        CREATE TABLE IF NOT EXISTS `user_profiles` (
                            `id` TEXT NOT NULL PRIMARY KEY,
                            `dailyGoalMl` REAL NOT NULL,
                            `weightKg` REAL NOT NULL,
                            `activityLevel` TEXT NOT NULL,
                            `onboardingCompleted` INTEGER NOT NULL,
                            `selectedDogId` TEXT NOT NULL,
                            `createdAt` INTEGER NOT NULL,
                            `lastCountedGoalDate` TEXT,
                            `pendingEncounterDogId` TEXT,
                            `lastDogPenaltyDate` TEXT,
                            `penaltyWindowsApplied` INTEGER NOT NULL DEFAULT 0
                        )
                        """.trimIndent()
                    )
                    db.execSQL(
                        """
                        CREATE TABLE IF NOT EXISTS `water_records` (
                            `id` TEXT NOT NULL PRIMARY KEY,
                            `amountMl` REAL NOT NULL,
                            `timestamp` INTEGER NOT NULL,
                            `drinkTypeId` TEXT NOT NULL,
                            `hydrationAmountMl` REAL NOT NULL,
                            `note` TEXT
                        )
                        """.trimIndent()
                    )
                    db.execSQL(
                        """
                        CREATE TABLE IF NOT EXISTS `unlocked_dogs` (
                            `dogId` TEXT NOT NULL PRIMARY KEY,
                            `unlockedAt` INTEGER NOT NULL
                        )
                        """.trimIndent()
                    )
                    db.execSQL(
                        """
                        CREATE TABLE IF NOT EXISTS `away_dogs` (
                            `dogId` TEXT NOT NULL PRIMARY KEY,
                            `awayAt` INTEGER NOT NULL
                        )
                        """.trimIndent()
                    )
                }

                override fun onUpgrade(db: SupportSQLiteDatabase, oldVersion: Int, newVersion: Int) {}
            })
            .build()

        val helper = helperFactory.create(config)
        val db = helper.writableDatabase

        // Seed rich V3 user data
        db.execSQL(
            """
            INSERT INTO `user_profiles` (
                `id`, `dailyGoalMl`, `weightKg`, `activityLevel`, `onboardingCompleted`,
                `selectedDogId`, `createdAt`, `lastCountedGoalDate`, `pendingEncounterDogId`,
                `lastDogPenaltyDate`, `penaltyWindowsApplied`
            )
            VALUES (
                'default_user_profile', 2500.0, 72.0, 'very_active', 1,
                'dog_black', 1700000000000, '2026-08-10', 'dog_spotted',
                '2026-08-12', 2
            )
            """.trimIndent()
        )

        // Seed 5 water records with different attributes
        db.execSQL("INSERT INTO `water_records` VALUES ('rec_1', 250.0, 1700000010000, 'water', 250.0, 'Morning glass')")
        db.execSQL("INSERT INTO `water_records` VALUES ('rec_2', 350.0, 1700000020000, 'tea', 332.5, 'Oolong tea')")
        db.execSQL("INSERT INTO `water_records` VALUES ('rec_3', 200.0, 1700000030000, 'coffee', 170.0, 'Espresso')")
        db.execSQL("INSERT INTO `water_records` VALUES ('rec_4', 500.0, 1700000040000, 'water', 500.0, null)")
        db.execSQL("INSERT INTO `water_records` VALUES ('rec_5', 300.0, 1700000050000, 'milk', 270.0, 'Bedtime milk')")

        // Seed 3 unlocked dogs
        db.execSQL("INSERT INTO `unlocked_dogs` VALUES ('dog_white', 1700000001000)")
        db.execSQL("INSERT INTO `unlocked_dogs` VALUES ('dog_yellow', 1700000002000)")
        db.execSQL("INSERT INTO `unlocked_dogs` VALUES ('dog_black', 1700000003000)")

        // Seed 1 away dog
        db.execSQL("INSERT INTO `away_dogs` VALUES ('dog_black', 1700000004000)")

        return db
    }

    @Test
    fun testV3DatabaseUpgradeToV4WithMultipleRecordsAndVerifyZeroDataLoss() {
        // 1. Create a genuine V3 database on disk and close it
        val v3Db = createV3Database()
        v3Db.close()

        // 2. Open via Room at version 4 applying MIGRATION_3_4
        val roomDb = Room.databaseBuilder(context, AppDatabase::class.java, dbName)
            .addMigrations(AppDatabase.MIGRATION_3_4)
            .allowMainThreadQueries()
            .build()

        // 3. Verify user profile: all 11 original fields preserved + 11 new fields safely defaulted
        val profile = roomDb.userProfileDao().getProfile()
        assertNotNull(profile)
        assertEquals(2500.0, profile!!.dailyGoalMl, 0.001)
        assertEquals(72.0, profile.weightKg, 0.001)
        assertEquals("very_active", profile.activityLevel)
        assertTrue(profile.onboardingCompleted)
        assertEquals("dog_black", profile.selectedDogId)
        assertEquals(1700000000000L, profile.createdAt)
        assertEquals("2026-08-10", profile.lastCountedGoalDate)
        assertEquals("dog_spotted", profile.pendingEncounterDogId)
        assertEquals("2026-08-12", profile.lastDogPenaltyDate)
        assertEquals(2, profile.penaltyWindowsApplied)
        // Check new defaulted columns in v4
        assertEquals("field_morning_paddy", profile.selectedFieldId)
        assertEquals(0, profile.currentStreak)
        assertEquals(0, profile.longestStreak)
        assertNull(profile.lastHydrationDate)
        assertTrue(profile.notificationsEnabled)
        assertEquals("ml", profile.volumeUnit)
        assertEquals("kg", profile.weightUnit)
        assertNull(profile.biologicalSex)
        assertEquals(0, profile.totalGoalDays)
        assertEquals(0, profile.dogUnlockProgress)
        assertEquals("[]", profile.countedGoalDatesJson)
        assertEquals("[]", profile.retroactiveDatesJson)

        // 4. Verify all 5 water records: zero data loss, correct defaults for new snapshot columns
        val records = roomDb.waterRecordDao().getRecordsBetweenSync(0, Long.MAX_VALUE)
        assertEquals(5, records.size)
        val recMap = records.associateBy { it.id }

        val r1 = recMap["rec_1"]!!
        assertEquals(250.0, r1.amountMl, 0.001)
        assertEquals("water", r1.drinkTypeId)
        assertEquals(250.0, r1.hydrationAmountMl, 0.001)
        assertEquals("Morning glass", r1.note)
        assertEquals(1.0, r1.hydrationFactor, 0.001)
        assertNull(r1.drinkName)
        assertNull(r1.drinkIcon)

        val r2 = recMap["rec_2"]!!
        assertEquals(350.0, r2.amountMl, 0.001)
        assertEquals("tea", r2.drinkTypeId)
        assertEquals(332.5, r2.hydrationAmountMl, 0.001)
        assertEquals("Oolong tea", r2.note)
        assertEquals(1.0, r2.hydrationFactor, 0.001)

        val r3 = recMap["rec_3"]!!
        assertEquals(200.0, r3.amountMl, 0.001)
        assertEquals("coffee", r3.drinkTypeId)
        assertEquals(170.0, r3.hydrationAmountMl, 0.001)

        val r4 = recMap["rec_4"]!!
        assertEquals(500.0, r4.amountMl, 0.001)
        assertNull(r4.note)

        val r5 = recMap["rec_5"]!!
        assertEquals(300.0, r5.amountMl, 0.001)
        assertEquals("milk", r5.drinkTypeId)
        assertEquals(270.0, r5.hydrationAmountMl, 0.001)

        // 5. Verify unlocked dogs: exactly 3 dogs preserved
        val unlockedDogIds = roomDb.unlockedDogDao().getAllUnlockedDogIdsSync()
        assertEquals(3, unlockedDogIds.size)
        assertTrue(unlockedDogIds.contains("dog_white"))
        assertTrue(unlockedDogIds.contains("dog_yellow"))
        assertTrue(unlockedDogIds.contains("dog_black"))

        // 6. Verify away dogs: exactly 1 dog preserved
        val awayDogIds = roomDb.awayDogDao().getAllAwayDogIdsSync()
        assertEquals(1, awayDogIds.size)
        assertEquals("dog_black", awayDogIds[0])
        assertTrue(roomDb.awayDogDao().isDogAwaySync("dog_black"))

        // 7. Verify new v4 tables can be written to and queried without error
        roomDb.customDrinkDao().insertCustomDrink(CustomDrinkEntity("cd_custom_1", "Lemon Green Tea", "leaf.fill", "Tea", 0.94))
        assertEquals(1, roomDb.customDrinkDao().getAllCustomDrinksSync().size)

        roomDb.userAchievementDao().unlockAchievement(UserAchievementEntity("ua_1", "ach_streak_3"))
        assertTrue(roomDb.userAchievementDao().isAchievementUnlockedSync("ach_streak_3"))

        roomDb.userChallengeProgressDao().upsertProgress(UserChallengeProgressEntity("ucp_1", "chal_7_days", 1700000000000L, 4, false))
        val chal = roomDb.userChallengeProgressDao().getProgressByChallengeIdSync("chal_7_days")
        assertNotNull(chal)
        assertEquals(4, chal!!.currentDay)

        roomDb.close()
    }
}
