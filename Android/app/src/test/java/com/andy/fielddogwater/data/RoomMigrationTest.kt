package com.andy.fielddogwater.data

import android.content.Context
import androidx.room.Room
import androidx.sqlite.db.SupportSQLiteDatabase
import androidx.sqlite.db.framework.FrameworkSQLiteOpenHelperFactory
import androidx.test.core.app.ApplicationProvider
import com.andy.fielddogwater.data.local.AppDatabase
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
import java.io.File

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
        assertTrue(cursor.isNull(2)) // lastCountedGoalDate is null
        assertTrue(cursor.isNull(3)) // pendingEncounterDogId is null
        cursor.close()

        // Verify water_records preserved
        val recCursor = db.query("SELECT id, amountMl FROM water_records WHERE id = 'rec_1'")
        assertTrue(recCursor.moveToFirst())
        assertEquals(300.0, recCursor.getDouble(1), 0.001)
        recCursor.close()

        // Verify unlocked_dogs preserved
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
        assertTrue(cursor.isNull(2)) // lastCountedGoalDate is null
        assertTrue(cursor.isNull(3)) // pendingEncounterDogId is null
        assertTrue(cursor.isNull(4)) // lastDogPenaltyDate is null
        assertEquals(0, cursor.getInt(5)) // penaltyWindowsApplied is 0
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
    fun testRoomDatabaseBuilderWithMigrationsWorksEndToEnd() {
        // First create v1 db on disk
        val rawDb = createV1Database()
        rawDb.close()

        // Now open with Room using the migration array (without destructive fallback)
        val roomDb = Room.databaseBuilder(context, AppDatabase::class.java, dbName)
            .addMigrations(AppDatabase.MIGRATION_1_2, AppDatabase.MIGRATION_2_3, AppDatabase.MIGRATION_1_3)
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
        assertNull(profile.lastCountedGoalDate)
        assertNull(profile.pendingEncounterDogId)
        assertNull(profile.lastDogPenaltyDate)
        assertEquals(0, profile.penaltyWindowsApplied)

        // Verify water record
        val records = roomDb.waterRecordDao().getRecordsBetweenSync(0, Long.MAX_VALUE)
        assertEquals(1, records.size)
        assertEquals("rec_1", records[0].id)
        assertEquals(300.0, records[0].amountMl, 0.001)

        // Verify unlocked dogs
        val unlockedIds = roomDb.unlockedDogDao().getAllUnlockedDogIdsSync()
        assertEquals(2, unlockedIds.size)
        assertTrue(unlockedIds.contains("dog_white"))
        assertTrue(unlockedIds.contains("dog_yellow"))

        // Verify away dog operations
        assertEquals(0, roomDb.awayDogDao().getAllAwayDogIdsSync().size)
        roomDb.awayDogDao().insertAwayDog(com.andy.fielddogwater.data.local.entity.AwayDogEntity("dog_yellow", 400000L))
        assertEquals(1, roomDb.awayDogDao().getAllAwayDogIdsSync().size)
        assertTrue(roomDb.awayDogDao().isDogAwaySync("dog_yellow"))

        roomDb.close()
    }
}
