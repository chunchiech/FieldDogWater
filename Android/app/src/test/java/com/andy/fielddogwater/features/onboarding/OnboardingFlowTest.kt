package com.andy.fielddogwater.features.onboarding

import kotlinx.coroutines.runBlocking
import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import com.andy.fielddogwater.catalog.DogCatalog
import com.andy.fielddogwater.data.local.AppDatabase
import com.andy.fielddogwater.data.local.entity.UserProfileEntity
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.domain.calculator.HydrationCalculator
import com.andy.fielddogwater.domain.model.ActivityLevel
import com.andy.fielddogwater.domain.usecase.CompleteOnboardingUseCase
import com.andy.fielddogwater.domain.usecase.GetUserProfileUseCase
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
class OnboardingFlowTest {

    private lateinit var database: AppDatabase
    private lateinit var userProfileRepository: UserProfileRepository
    private lateinit var completeOnboardingUseCase: CompleteOnboardingUseCase
    private lateinit var getUserProfileUseCase: GetUserProfileUseCase

    @Before
    fun setUp() = runBlocking {
        val context = ApplicationProvider.getApplicationContext<Context>()
        database = Room.inMemoryDatabaseBuilder(context, AppDatabase::class.java)
            .allowMainThreadQueries()
            .build()
        userProfileRepository = UserProfileRepository(database.userProfileDao())
        completeOnboardingUseCase = CompleteOnboardingUseCase(userProfileRepository)
        getUserProfileUseCase = GetUserProfileUseCase(userProfileRepository)
    }

    @After
    fun tearDown() = runBlocking {
        database.close()
    }

    @Test
    fun testInitialStatePriorToOnboarding() = runBlocking {
        val profile = getUserProfileUseCase.getSync()
        assertNotNull(profile)
        assertFalse(profile.onboardingCompleted)
        assertEquals("dog_white", profile.selectedDogId)
        assertNull(profile.lastCountedGoalDate)
        assertNull(profile.pendingEncounterDogId)
        assertEquals(0, profile.penaltyWindowsApplied)
    }

    @Test
    fun testCompleteOnboardingDoesNotTriggerGoalDayOrEncounter() = runBlocking {
        // Complete onboarding
        val weight = 70.0
        val activity = ActivityLevel.MODERATE
        val goal = HydrationCalculator.estimateDailyGoal(weight, activity)

        completeOnboardingUseCase(
            weightKg = weight,
            activityLevel = activity.id,
            dailyGoalMl = goal
        )

        val updatedProfile = getUserProfileUseCase.getSync()
        assertTrue(updatedProfile.onboardingCompleted)
        assertEquals(70.0, updatedProfile.weightKg, 0.001)
        assertEquals(ActivityLevel.MODERATE.id, updatedProfile.activityLevel)
        assertEquals(goal, updatedProfile.dailyGoalMl, 0.001)
        // Companion remains default dog_white
        assertEquals("dog_white", updatedProfile.selectedDogId)
        // CRITICAL: Must NOT count today as Goal Day or trigger dog encounter during onboarding!
        assertNull(updatedProfile.lastCountedGoalDate)
        assertNull(updatedProfile.pendingEncounterDogId)
    }

    @Test
    fun testDynamicCatalogSizeInCopy() = runBlocking {
        // Confirm dynamic rural dogs count matches catalog
        val expectedCount = DogCatalog.ruralDogs.size
        assertEquals(105, expectedCount)
        val copyText = "Catalog contains ${DogCatalog.ruralDogs.size} field dogs"
        assertTrue(copyText.contains("105"))
    }
}
