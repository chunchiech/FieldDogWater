package com.andy.fielddogwater.domain.dog

import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import com.andy.fielddogwater.catalog.DogCatalog
import com.andy.fielddogwater.data.local.AppDatabase
import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.domain.pro.SimpleProAccessProvider
import com.andy.fielddogwater.domain.usecase.GetAvailableEncounterDogUseCase
import com.andy.fielddogwater.domain.usecase.GetDogCollectionUseCase
import com.andy.fielddogwater.domain.usecase.SelectCompanionDogUseCase
import com.andy.fielddogwater.domain.usecase.UnlockDogUseCase
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class DogSystemTest {

    private lateinit var database: AppDatabase
    private lateinit var dogRepository: DogRepository
    private lateinit var proAccessProvider: SimpleProAccessProvider
    private lateinit var getDogCollectionUseCase: GetDogCollectionUseCase
    private lateinit var getAvailableEncounterDogUseCase: GetAvailableEncounterDogUseCase
    private lateinit var unlockDogUseCase: UnlockDogUseCase
    private lateinit var selectCompanionDogUseCase: SelectCompanionDogUseCase

    @Before
    fun setup() {
        val context = ApplicationProvider.getApplicationContext<Context>()
        database = Room.inMemoryDatabaseBuilder(context, AppDatabase::class.java)
            .allowMainThreadQueries()
            .build()

        // Ensure default profile exists for companion selection
        database.userProfileDao().insertOrUpdate(
            com.andy.fielddogwater.data.local.entity.UserProfileEntity()
        )

        dogRepository = DogRepository(database.unlockedDogDao(), database.userProfileDao(), database.awayDogDao())
        proAccessProvider = SimpleProAccessProvider(initialPro = false)

        getDogCollectionUseCase = GetDogCollectionUseCase(dogRepository, proAccessProvider)
        getAvailableEncounterDogUseCase = GetAvailableEncounterDogUseCase(dogRepository)
        unlockDogUseCase = UnlockDogUseCase(dogRepository)
        selectCompanionDogUseCase = SelectCompanionDogUseCase(dogRepository, proAccessProvider)
    }

    @After
    fun tearDown() {
        database.close()
    }

    @Test
    fun testCatalogCountsAndRosters() {
        // Total dogs = 106
        assertEquals(106, DogCatalog.allDogs.size)
        // General rural dogs = 105
        assertEquals(105, DogCatalog.ruralDogs.size)
        // Special collection dogs = 1
        assertEquals(1, DogCatalog.specialCollectionDogs.size)
        // Verify Corgi identity
        assertEquals("dog_corgi_miniature", DogCatalog.corgiMiniatureDog.id)
    }

    @Test
    fun testCorgiNotInGeneralUnlockPool() {
        // Corgi must NOT be in general rural dogs pool
        val corgiInRuralPool = DogCatalog.ruralDogs.any { it.id == DogCatalog.corgiMiniatureDog.id }
        assertFalse(corgiInRuralPool)
        assertTrue(DogCatalog.corgiMiniatureDog.isSpecialCollection)
    }

    @Test
    fun testCorgiAlwaysAvailableForFreeAndProUsers() = runBlocking {
        // Under Free mode
        proAccessProvider.setPro(false)
        var collection = getDogCollectionUseCase().first()
        val corgiStatusFree = collection.first { it.dog.id == DogCatalog.corgiMiniatureDog.id }
        assertTrue(corgiStatusFree.isUnlocked)

        // Under PRO mode
        proAccessProvider.setPro(true)
        collection = getDogCollectionUseCase().first()
        val corgiStatusPro = collection.first { it.dog.id == DogCatalog.corgiMiniatureDog.id }
        assertTrue(corgiStatusPro.isUnlocked)
    }

    @Test
    fun testFreeUserUnlockFlowAndNoDuplicateUnlock() = runBlocking {
        // Little White is default unlocked
        assertTrue(dogRepository.isDogUnlockedSync(DogCatalog.littleWhiteDog.id))

        // Get next available locked dog in general pool
        val encounterDog = getAvailableEncounterDogUseCase()
        assertNotNull(encounterDog)
        val dogIdToUnlock = encounterDog!!.id

        // First unlock succeeds
        val unlockedFirstTime = unlockDogUseCase(dogIdToUnlock)
        assertTrue(unlockedFirstTime)
        assertTrue(dogRepository.isDogUnlockedSync(dogIdToUnlock))

        // Second unlock of the same dog must be rejected (no duplicate unlock)
        val unlockedSecondTime = unlockDogUseCase(dogIdToUnlock)
        assertFalse(unlockedSecondTime)

        // Verify permanent persistence in Room
        val persistedInDao = database.unlockedDogDao().isDogUnlockedSync(dogIdToUnlock)
        assertTrue(persistedInDao)
    }

    @Test
    fun testProCanAccessAll105GeneralDogs() = runBlocking {
        // Enable PRO
        proAccessProvider.setPro(true)

        val collection = getDogCollectionUseCase().first()
        // In PRO mode, all 106 dogs (105 rural + 1 corgi) must be unlocked
        assertEquals(106, collection.size)
        assertTrue(collection.all { it.isUnlocked })

        // Check specifically that every dog in ruralDogs is accessible
        val ruralIds = DogCatalog.ruralDogs.map { it.id }.toSet()
        val unlockedRuralDogs = collection.filter { ruralIds.contains(it.dog.id) }
        assertEquals(105, unlockedRuralDogs.size)
        assertTrue(unlockedRuralDogs.all { it.isUnlocked })
    }

    @Test
    fun testSelectCompanionDog() = runBlocking {
        // Little White is unlocked by default, can be selected
        val selectWhiteSuccess = selectCompanionDogUseCase(DogCatalog.littleWhiteDog.id)
        assertTrue(selectWhiteSuccess)
        assertEquals(DogCatalog.littleWhiteDog.id, dogRepository.getSelectedDogIdFlow().first())

        // Special Corgi is always unlocked, can be selected
        val selectCorgiSuccess = selectCompanionDogUseCase(DogCatalog.corgiMiniatureDog.id)
        assertTrue(selectCorgiSuccess)
        assertEquals(DogCatalog.corgiMiniatureDog.id, dogRepository.getSelectedDogIdFlow().first())

        // A locked dog cannot be selected
        val lockedDog = DogCatalog.defaultYellowDog.id // not unlocked yet
        val selectLockedSuccess = selectCompanionDogUseCase(lockedDog)
        assertFalse(selectLockedSuccess)
        // Companion remains Corgi
        assertEquals(DogCatalog.corgiMiniatureDog.id, dogRepository.getSelectedDogIdFlow().first())
    }
}
