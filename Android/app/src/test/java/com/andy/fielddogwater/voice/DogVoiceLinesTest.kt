package com.andy.fielddogwater.voice

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Test

class DogVoiceLinesTest {

    @Test
    fun testAllSevenEventsExistInEnum() {
        val expected = setOf(
            DogVoiceEvent.DOG_TAP,
            DogVoiceEvent.WATER_RECORDED,
            DogVoiceEvent.WATER_GOAL_COMPLETED,
            DogVoiceEvent.DOG_UNLOCKED,
            DogVoiceEvent.WATER_REMINDER,
            DogVoiceEvent.QUICK_ADD_SUCCESS,
            DogVoiceEvent.ENCOURAGEMENT
        )
        assertEquals(expected, DogVoiceEvent.entries.toSet())
    }

    @Test
    fun testEveryEventHasAtLeastThreeLinesInBothLanguages() {
        for (event in DogVoiceEvent.entries) {
            val zhLines = DogVoiceLines.getFallbackLines(event, isEnglish = false)
            val enLines = DogVoiceLines.getFallbackLines(event, isEnglish = true)

            assertTrue("Event $event must have at least 3 zh lines", zhLines.size >= 3)
            assertTrue("Event $event must have at least 3 en lines", enLines.size >= 3)

            for (line in zhLines) {
                assertFalse("Line in $event zh must not be blank", line.isBlank())
            }
            for (line in enLines) {
                assertFalse("Line in $event en must not be blank", line.isBlank())
            }
        }
    }

    @Test
    fun testResolveVoiceLine_FallsBackCleanlyWithoutContext() {
        for (event in DogVoiceEvent.entries) {
            val zhLine = DogVoiceLines.resolveVoiceLine(null, event, isEnglish = false)
            val enLine = DogVoiceLines.resolveVoiceLine(null, event, isEnglish = true)

            assertNotNull(zhLine)
            assertNotNull(enLine)
            assertTrue(zhLine.isNotBlank())
            assertTrue(enLine.isNotBlank())
        }
    }

    @Test
    fun testStringResIds_MappedForEveryEvent() {
        for (event in DogVoiceEvent.entries) {
            val resIds = DogVoiceLines.getStringResIds(event)
            assertTrue("Event $event must have mapped string resource IDs", resIds.isNotEmpty())
            assertTrue("Event $event must have at least 3 resource IDs", resIds.size >= 3)
        }
    }
}
