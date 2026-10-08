package com.andy.fielddogwater.billing

import android.app.Activity
import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import com.andy.fielddogwater.catalog.DogCatalog
import com.andy.fielddogwater.data.local.AppDatabase
import com.andy.fielddogwater.data.local.entity.AwayDogEntity
import com.andy.fielddogwater.data.local.entity.UnlockedDogEntity
import com.andy.fielddogwater.data.local.entity.UserProfileEntity
import com.andy.fielddogwater.data.local.entity.WaterRecordEntity
import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.domain.pro.BillingProAccessProvider
import com.andy.fielddogwater.domain.usecase.GetDogCollectionUseCase
import com.andy.fielddogwater.domain.usecase.SelectCompanionDogUseCase
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.test.runTest
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class BillingProEntitlementRegressionTest {

    private lateinit var database: AppDatabase
    private lateinit var dogRepository: DogRepository
    private lateinit var fakeBillingRepository: FakeBillingRepository
    private lateinit var proAccessProvider: BillingProAccessProvider
    private lateinit var getDogCollectionUseCase: GetDogCollectionUseCase
    private lateinit var selectCompanionDogUseCase: SelectCompanionDogUseCase
    private lateinit var activity: Activity

    @Before
    fun setUp() {
        activity = Robolectric.buildActivity(Activity::class.java).setup().get()
        val context = ApplicationProvider.getApplicationContext<Context>()
        database = Room.inMemoryDatabaseBuilder(context, AppDatabase::class.java)
            .allowMainThreadQueries()
            .build()

        // Seed initial user profile with dog_white companion
        database.userProfileDao().insertOrUpdate(UserProfileEntity(selectedDogId = "dog_white"))

        // Seed 3 permanently unlocked dogs for free user
        database.unlockedDogDao().unlockDog(UnlockedDogEntity("dog_white"))
        database.unlockedDogDao().unlockDog(UnlockedDogEntity("dog_yellow"))
        database.unlockedDogDao().unlockDog(UnlockedDogEntity("dog_black"))

        dogRepository = DogRepository(database.unlockedDogDao(), database.userProfileDao(), database.awayDogDao())
        fakeBillingRepository = FakeBillingRepository()
        proAccessProvider = BillingProAccessProvider(fakeBillingRepository)

        getDogCollectionUseCase = GetDogCollectionUseCase(dogRepository, proAccessProvider)
        selectCompanionDogUseCase = SelectCompanionDogUseCase(dogRepository, proAccessProvider)
    }

    @After
    fun tearDown() {
        database.close()
    }

    @Test
    fun testFreeUserHasOnlyFreeDogsUnlocked() = runTest {
        // Free user initial state
        assertFalse("Free user should not have PRO", proAccessProvider.isPro)

        // Database must have exactly 3 unlocked dogs
        val dbUnlockedDogIds = database.unlockedDogDao().getAllUnlockedDogIdsSync()
        assertEquals(3, dbUnlockedDogIds.size)

        val collection = getDogCollectionUseCase().first()
        val unlockedInCollection = collection.filter { it.isUnlocked }

        // 3 free dogs + 1 special corgi (always free) = 4
        assertEquals(4, unlockedInCollection.size)
        assertTrue(unlockedInCollection.any { it.dog.id == "dog_white" })
        assertTrue(unlockedInCollection.any { it.dog.id == "dog_yellow" })
        assertTrue(unlockedInCollection.any { it.dog.id == "dog_black" })
        assertTrue(unlockedInCollection.any { it.dog.id == "dog_corgi_miniature" })

        // Locked dog should not be accessible
        val spottedStatus = collection.first { it.dog.id == "dog_spotted" }
        assertFalse(spottedStatus.isUnlocked)

        // Free user cannot select locked dog as companion
        val selected = selectCompanionDogUseCase("dog_spotted")
        assertFalse(selected)
    }

    @Test
    fun testLifetimePurchaseGrantsAllDogsWithoutPollutingDatabase() = runTest {
        // Purchase Lifetime
        fakeBillingRepository.launchBillingFlow(
            activity,
            BillingProductIds.LIFETIME_PRODUCT_ID
        )

        assertTrue("PRO must be active", proAccessProvider.isPro)

        // CRITICAL: Room unlocked_dogs database must STILL HAVE ONLY 3 DOGS!
        val dbUnlockedDogIds = database.unlockedDogDao().getAllUnlockedDogIdsSync()
        assertEquals(
            "PRO purchase must NEVER insert 105 dogs into Room unlocked_dogs table",
            3,
            dbUnlockedDogIds.size
        )

        // All 106 dogs in collection are now accessible in memory
        val collection = getDogCollectionUseCase().first()
        val unlockedCount = collection.count { it.isUnlocked }
        assertEquals(106, unlockedCount)

        // User can now select any dog as companion
        val selected = selectCompanionDogUseCase("dog_spotted")
        assertTrue(selected)
        assertEquals("dog_spotted", database.userProfileDao().getProfile()?.selectedDogId)
    }

    @Test
    fun testAnnualPurchaseGrantsAllDogsWithoutPollutingDatabase() = runTest {
        // Purchase Annual
        fakeBillingRepository.launchBillingFlow(
            activity,
            BillingProductIds.ANNUAL_PRODUCT_ID
        )

        assertTrue(proAccessProvider.isPro)

        // Database must remain 3 dogs
        assertEquals(3, database.unlockedDogDao().getAllUnlockedDogIdsSync().size)

        // In memory all dogs unlocked
        val collection = getDogCollectionUseCase().first()
        assertEquals(106, collection.count { it.isUnlocked })
    }

    @Test
    fun testAnnualExpiryRevokesAccessAndRestoresFreeProgressWithoutDataLoss() = runTest {
        // 1. Purchase Annual
        fakeBillingRepository.launchBillingFlow(
            activity,
            BillingProductIds.ANNUAL_PRODUCT_ID
        )
        assertTrue(proAccessProvider.isPro)
        assertEquals(106, getDogCollectionUseCase().first().count { it.isUnlocked })

        // 2. Annual expires
        fakeBillingRepository.simulateAnnualExpiry()
        assertFalse("Expired subscription must revoke PRO", proAccessProvider.isPro)

        // 3. Database unlocked_dogs must STILL HAVE THE ORIGINAL 3 DOGS!
        val dbUnlockedDogIds = database.unlockedDogDao().getAllUnlockedDogIdsSync()
        assertEquals("User free progress must remain 3 dogs intact", 3, dbUnlockedDogIds.size)

        // 4. Collection access falls back to 3 free + 1 Corgi
        val collection = getDogCollectionUseCase().first()
        assertEquals(4, collection.count { it.isUnlocked })
        assertFalse(collection.first { it.dog.id == "dog_spotted" }.isUnlocked)
    }

    @Test
    fun testLifetimePrecedenceWhenAnnualExpires() = runTest {
        // User has both Lifetime and Annual
        fakeBillingRepository.simulateLifetimeAndAnnual()
        assertTrue(proAccessProvider.isPro)

        // Annual expires
        fakeBillingRepository.simulateAnnualExpiry()

        // PRO remains active because Lifetime is permanent
        assertTrue("Lifetime precedence guarantees PRO remains active", proAccessProvider.isPro)
        assertEquals(106, getDogCollectionUseCase().first().count { it.isUnlocked })
    }

    @Test
    fun testCorgiAlwaysAccessibleRegardlessOfBillingState() = runTest {
        // Free mode
        var collection = getDogCollectionUseCase().first()
        val corgiFree = collection.first { it.dog.id == DogCatalog.corgiMiniatureDog.id }
        assertTrue("Corgi must be unlocked for Free users", corgiFree.isUnlocked)

        // PRO mode
        fakeBillingRepository.simulateLifetimeAndAnnual()
        collection = getDogCollectionUseCase().first()
        val corgiPro = collection.first { it.dog.id == DogCatalog.corgiMiniatureDog.id }
        assertTrue("Corgi must remain unlocked for PRO users", corgiPro.isUnlocked)
    }

    @Test
    fun testBillingDoesNotTouchAwayDogsTable() = runTest {
        // Mark dog_black as away in field
        database.awayDogDao().insertAwayDog(AwayDogEntity("dog_black", 12345L))
        assertEquals(1, database.awayDogDao().getAllAwayDogIdsSync().size)

        // Purchase PRO
        fakeBillingRepository.launchBillingFlow(
            activity,
            BillingProductIds.LIFETIME_PRODUCT_ID
        )

        // away_dogs must remain completely untouched
        val awayDogsAfter = database.awayDogDao().getAllAwayDogIdsSync()
        assertEquals(1, awayDogsAfter.size)
        assertEquals("dog_black", awayDogsAfter[0])
    }

    @Test
    fun testBillingDoesNotTouchHydrationRecordsOrGoals() = runTest {
        // Insert water record
        val record = WaterRecordEntity(
            id = "w_test",
            amountMl = 450.0,
            hydrationAmountMl = 450.0
        )
        database.waterRecordDao().insertRecord(record)
        database.userProfileDao().insertOrUpdate(
            UserProfileEntity(
                dailyGoalMl = 2500.0,
                lastCountedGoalDate = "2026-08-16"
            )
        )

        // Purchase PRO
        fakeBillingRepository.launchBillingFlow(
            activity,
            BillingProductIds.ANNUAL_PRODUCT_ID
        )

        // Verify hydration records and profile goal
        val records = database.waterRecordDao().getRecordsBetweenSync(0, Long.MAX_VALUE)
        assertEquals(1, records.size)
        assertEquals(450.0, records[0].amountMl, 0.001)

        val profile = database.userProfileDao().getProfile()
        assertEquals(2500.0, profile?.dailyGoalMl ?: 0.0, 0.001)
        assertEquals("2026-08-16", profile?.lastCountedGoalDate)
    }
}
