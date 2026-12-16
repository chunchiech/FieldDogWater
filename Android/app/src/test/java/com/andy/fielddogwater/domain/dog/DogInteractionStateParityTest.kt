package com.andy.fielddogwater.domain.dog

import com.andy.fielddogwater.domain.model.CuteActionType
import com.andy.fielddogwater.domain.model.DogInteractionState
import com.andy.fielddogwater.domain.model.DogPuppetState
import com.andy.fielddogwater.domain.model.PettingType
import com.andy.fielddogwater.domain.model.PlayActionType
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * 1:1 Parity tests against iOS `DogInteractionStateTests.swift`.
 */
class DogInteractionStateParityTest {

    @Test
    fun `priority hierarchy matches iOS specifications`() {
        assertEquals(0, DogInteractionState.Idle.priority)
        assertEquals(20, DogInteractionState.Sleeping.priority)
        assertEquals(30, DogInteractionState.Happy.priority)
        assertEquals(40, DogInteractionState.Speaking.priority)
        assertEquals(45, DogInteractionState.Playing(PlayActionType.BOUNCE).priority)
        assertEquals(50, DogInteractionState.Petting(PettingType.Head).priority)
        assertEquals(50, DogInteractionState.Petting(PettingType.Ears).priority)
        assertEquals(50, DogInteractionState.Petting(PettingType.Body(CuteActionType.BOUNCE)).priority)
        assertEquals(50, DogInteractionState.Petting(PettingType.Belly).priority)
        assertEquals(60, DogInteractionState.Petting(PettingType.Continuous).priority)
        assertEquals(65, DogInteractionState.Petting(PettingType.BellyRoll).priority)
        assertEquals(75, DogInteractionState.Greeting.priority)
        assertEquals(90, DogInteractionState.Drinking.priority)
        assertEquals(100, DogInteractionState.Celebration.priority)
    }

    @Test
    fun `transition preemption rules match iOS`() {
        // Higher or equal priority can preempt lower
        assertTrue(DogInteractionState.Idle.canTransition(DogInteractionState.Petting(PettingType.Head)))
        assertTrue(DogInteractionState.Petting(PettingType.Head).canTransition(DogInteractionState.Greeting))
        assertTrue(DogInteractionState.Greeting.canTransition(DogInteractionState.Drinking))
        assertTrue(DogInteractionState.Drinking.canTransition(DogInteractionState.Celebration))

        // Same state can always transition
        assertTrue(DogInteractionState.Drinking.canTransition(DogInteractionState.Drinking))

        // Reset to Idle is always allowed
        assertTrue(DogInteractionState.Celebration.canTransition(DogInteractionState.Idle))
        assertTrue(DogInteractionState.Drinking.canTransition(DogInteractionState.Idle))

        // Critical states (priority >= 90) CANNOT be preempted by lower priority
        assertFalse(DogInteractionState.Celebration.canTransition(DogInteractionState.Petting(PettingType.Head)))
        assertFalse(DogInteractionState.Celebration.canTransition(DogInteractionState.Drinking))
        assertFalse(DogInteractionState.Drinking.canTransition(DogInteractionState.Petting(PettingType.Head)))
        assertFalse(DogInteractionState.Drinking.canTransition(DogInteractionState.Greeting))

        // Sleeping puppy can be woken up by any touch or higher state
        assertTrue(DogInteractionState.Sleeping.canTransition(DogInteractionState.Petting(PettingType.Head)))
        assertTrue(DogInteractionState.Sleeping.canTransition(DogInteractionState.Greeting))
    }

    @Test
    fun `auto return durations match iOS exact timings`() {
        assertNull(DogInteractionState.Idle.autoReturnDurationMillis)
        assertNull(DogInteractionState.Sleeping.autoReturnDurationMillis)
        assertEquals(2500L, DogInteractionState.Celebration.autoReturnDurationMillis)
        assertEquals(1400L, DogInteractionState.Drinking.autoReturnDurationMillis)
        assertEquals(2000L, DogInteractionState.Greeting.autoReturnDurationMillis)
        assertEquals(1800L, DogInteractionState.Petting(PettingType.Head).autoReturnDurationMillis)
        assertEquals(1500L, DogInteractionState.Petting(PettingType.Ears).autoReturnDurationMillis)
        assertEquals(1200L, DogInteractionState.Petting(PettingType.Body(CuteActionType.BOUNCE)).autoReturnDurationMillis)
        assertEquals(1600L, DogInteractionState.Petting(PettingType.Belly).autoReturnDurationMillis)
        assertEquals(2200L, DogInteractionState.Petting(PettingType.BellyRoll).autoReturnDurationMillis)
        assertEquals(2400L, DogInteractionState.Petting(PettingType.Continuous).autoReturnDurationMillis)
        assertEquals(1800L, DogInteractionState.Petting(PettingType.Nuzzle).autoReturnDurationMillis)
        assertEquals(1300L, DogInteractionState.Playing(PlayActionType.BOUNCE).autoReturnDurationMillis)
        assertEquals(2000L, DogInteractionState.Speaking.autoReturnDurationMillis)
        assertEquals(1500L, DogInteractionState.Happy.autoReturnDurationMillis)
    }

    @Test
    fun `legacy puppet state conversion matches iOS`() {
        assertEquals(DogPuppetState.NORMAL, DogInteractionState.Idle.legacyPuppetState)
        assertEquals(DogPuppetState.REMINDER_PROMPT, DogInteractionState.Greeting.legacyPuppetState)
        assertEquals(DogPuppetState.SPOILED_NUZZLE, DogInteractionState.Petting(PettingType.Head).legacyPuppetState)
        assertEquals(DogPuppetState.CUTE_ACTION, DogInteractionState.Petting(PettingType.Body(CuteActionType.BOUNCE)).legacyPuppetState)
        assertEquals(DogPuppetState.IDLE_REST, DogInteractionState.Sleeping.legacyPuppetState)
        assertEquals(DogPuppetState.HAPPY_JUMP, DogInteractionState.Drinking.legacyPuppetState)
        assertEquals(DogPuppetState.CELEBRATE_GOAL, DogInteractionState.Celebration.legacyPuppetState)

        // Reverse conversion
        assertEquals(DogInteractionState.Idle, DogPuppetState.NORMAL.toInteractionState)
        assertEquals(DogInteractionState.Petting(PettingType.Head), DogPuppetState.SPOILED_NUZZLE.toInteractionState)
        assertEquals(DogInteractionState.Drinking, DogPuppetState.HAPPY_JUMP.toInteractionState)
        assertEquals(DogInteractionState.Celebration, DogPuppetState.CELEBRATE_GOAL.toInteractionState)
        assertEquals(DogInteractionState.Sleeping, DogPuppetState.IDLE_REST.toInteractionState)
        assertEquals(DogInteractionState.Greeting, DogPuppetState.REMINDER_PROMPT.toInteractionState)
    }
}
