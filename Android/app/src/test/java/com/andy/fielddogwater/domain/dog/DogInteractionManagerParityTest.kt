package com.andy.fielddogwater.domain.dog

import com.andy.fielddogwater.domain.model.CuteActionType
import com.andy.fielddogwater.domain.model.DogInteractionManager
import com.andy.fielddogwater.domain.model.DogInteractionState
import com.andy.fielddogwater.domain.model.PettingType
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.test.setMain
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

@OptIn(ExperimentalCoroutinesApi::class)
class DogInteractionManagerParityTest {

    private val testDispatcher = StandardTestDispatcher()
    private val testScope = TestScope(testDispatcher)
    private lateinit var manager: DogInteractionManager

    @Before
    fun setUp() {
        Dispatchers.setMain(testDispatcher)
        manager = DogInteractionManager(testScope)
    }

    @After
    fun tearDown() {
        Dispatchers.resetMain()
    }

    @Test
    fun `initial state is idle and waking`() {
        assertEquals(DogInteractionState.Idle, manager.currentState.value)
        assertFalse(manager.isSleeping)
        assertEquals(0, manager.consecutivePetCount.value)
    }

    @Test
    fun `pet head increments combo and triggers head petting`() = testScope.runTest {
        manager.petHead()
        assertEquals(1, manager.consecutivePetCount.value)
        assertEquals(PettingType.Head, manager.lastPettingType)
        assertTrue(manager.currentState.value is DogInteractionState.Petting)
    }

    @Test
    fun `pet head 4 times triggers continuous petting`() = testScope.runTest {
        manager.petHead()
        manager.petHead()
        manager.petHead()
        manager.petHead() // 4th tap triggers continuous
        assertEquals(PettingType.Continuous, manager.lastPettingType)
        assertEquals(DogInteractionState.Petting(PettingType.Continuous), manager.currentState.value)
    }

    @Test
    fun `consecutive pet count resets after inactivity threshold`() = testScope.runTest {
        manager.petHead()
        assertEquals(1, manager.consecutivePetCount.value)

        advanceTimeBy(DogInteractionManager.COMBO_RESET_DELAY_MS + 100L)
        assertEquals(0, manager.consecutivePetCount.value)
    }

    @Test
    fun `pet body uses anti-repeat random selection`() = testScope.runTest {
        var previousAction: CuteActionType? = null
        repeat(10) {
            val action = manager.petBody()
            assertNotEquals(previousAction, action)
            previousAction = action
            assertEquals(PettingType.Body(action), manager.lastPettingType)
        }
    }

    @Test
    fun `pet belly transitions properly to Belly or BellyRoll`() = testScope.runTest {
        val isRoll = manager.petBelly()
        if (isRoll) {
            assertEquals(DogInteractionState.Petting(PettingType.BellyRoll), manager.currentState.value)
        } else {
            assertEquals(DogInteractionState.Petting(PettingType.Belly), manager.currentState.value)
        }
    }

    @Test
    fun `drinking success preempts lower priority states`() = testScope.runTest {
        manager.petHead()
        manager.triggerDrinkingSuccess()
        assertEquals(DogInteractionState.Drinking, manager.currentState.value)

        // Lower priority petting cannot preempt drinking
        val rejected = manager.requestTransition(DogInteractionState.Petting(PettingType.Head))
        assertFalse(rejected)
        assertEquals(DogInteractionState.Drinking, manager.currentState.value)
    }

    @Test
    fun `goal celebration has highest priority and cannot be interrupted`() = testScope.runTest {
        manager.triggerGoalCelebration()
        assertEquals(DogInteractionState.Celebration, manager.currentState.value)

        val rejectedDrinking = manager.requestTransition(DogInteractionState.Drinking)
        assertFalse(rejectedDrinking)

        val rejectedPet = manager.requestTransition(DogInteractionState.Petting(PettingType.Head))
        assertFalse(rejectedPet)

        assertEquals(DogInteractionState.Celebration, manager.currentState.value)
    }

    @Test
    fun `idle sleep timer transitions to sleeping after 25s threshold`() = testScope.runTest {
        manager.resetToIdle()
        assertEquals(DogInteractionState.Idle, manager.currentState.value)

        advanceTimeBy(DogInteractionManager.IDLE_SLEEP_THRESHOLD_MS + 500L)
        assertEquals(DogInteractionState.Sleeping, manager.currentState.value)
        assertTrue(manager.isSleeping)
    }

    @Test
    fun `wake up transitions sleeping back to idle`() = testScope.runTest {
        manager.sleep()
        assertTrue(manager.isSleeping)

        manager.wakeUp()
        assertFalse(manager.isSleeping)
        assertEquals(DogInteractionState.Idle, manager.currentState.value)
    }

    @Test
    fun `auto return returns to idle after duration`() = testScope.runTest {
        manager.petEars()
        assertEquals(DogInteractionState.Petting(PettingType.Ears), manager.currentState.value)

        // Ears auto-return duration is 1500ms
        advanceTimeBy(1600L)
        assertEquals(DogInteractionState.Idle, manager.currentState.value)
    }
}
