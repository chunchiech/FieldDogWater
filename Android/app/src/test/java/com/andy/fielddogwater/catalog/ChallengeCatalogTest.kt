package com.andy.fielddogwater.catalog

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Test

class ChallengeCatalogTest {

    @Test
    fun testExactCounts() {
        assertEquals(10, ChallengeCatalog.allChallenges.size)
    }

    @Test
    fun testUniqueIds() {
        val ids = ChallengeCatalog.allChallenges.map { it.id }
        assertEquals(10, ids.toSet().size)
    }

    @Test
    fun testAllFieldsNonBlank() {
        for (chal in ChallengeCatalog.allChallenges) {
            assertTrue("ID blank for ${chal.name}", chal.id.isNotBlank())
            assertTrue("Name blank for ${chal.id}", chal.name.isNotBlank())
            assertTrue("English name blank for ${chal.id}", chal.englishName.isNotBlank())
            assertTrue("Description blank for ${chal.id}", chal.description.isNotBlank())
            assertTrue("Icon blank for ${chal.id}", chal.icon.isNotBlank())
            assertTrue("Reward badge blank for ${chal.id}", chal.rewardBadge.isNotBlank())
            assertTrue("Duration must be > 0 for ${chal.id}", chal.durationDays > 0)
        }
    }

    @Test
    fun testValidDurations() {
        val validDurations = setOf(7, 10, 14, 30)
        for (chal in ChallengeCatalog.allChallenges) {
            assertTrue("Duration ${chal.durationDays} not in $validDurations for ${chal.id}", validDurations.contains(chal.durationDays))
        }
    }

    @Test
    fun testRewardDogIntegrity() {
        for (chal in ChallengeCatalog.allChallenges) {
            val dogId = chal.rewardDogId
            assertNotNull("Challenge ${chal.id} must have a reward dog", dogId)
            val dog = DogCatalog.findDogById(dogId)
            assertNotNull("Reward dog $dogId not found in DogCatalog for ${chal.id}", dog)
        }
    }

    @Test
    fun testFreeAndProChallengesCounts() {
        val freeCount = ChallengeCatalog.allChallenges.count { !it.premiumRequired }
        val proCount = ChallengeCatalog.allChallenges.count { it.premiumRequired }
        assertEquals(3, freeCount) // 7 days, morning water, weekend
        assertEquals(7, proCount)
    }

    @Test
    fun testFindChallengeById() {
        val found = ChallengeCatalog.findChallengeById("chal_7_days")
        assertNotNull(found)
        assertEquals("7 天飲水初體驗", found!!.name)
        assertEquals(7, found.durationDays)
        assertFalse(found.premiumRequired)
    }
}
