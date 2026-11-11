package com.andy.fielddogwater.catalog

import com.andy.fielddogwater.domain.model.AchievementMetricType
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Test

class AchievementCatalogTest {

    @Test
    fun testExactCounts() {
        assertEquals(8, AchievementCatalog.pastoralAchievements.size)
        assertEquals(12, AchievementCatalog.legacyAchievements.size)
        assertEquals(20, AchievementCatalog.allAchievements.size)
    }

    @Test
    fun testUniqueIds() {
        val ids = AchievementCatalog.allAchievements.map { it.id }
        assertEquals(20, ids.toSet().size)
    }

    @Test
    fun testAllFieldsNonBlank() {
        for (ach in AchievementCatalog.allAchievements) {
            assertTrue("ID blank for ${ach.name}", ach.id.isNotBlank())
            assertTrue("Name blank for ${ach.id}", ach.name.isNotBlank())
            assertTrue("English name blank for ${ach.id}", ach.englishName.isNotBlank())
            assertTrue("Description blank for ${ach.id}", ach.description.isNotBlank())
            assertTrue("Icon blank for ${ach.id}", ach.icon.isNotBlank())
            assertTrue("Required value must be > 0 for ${ach.id}", ach.requiredValue > 0.0)
        }
    }

    @Test
    fun testPastoralDogRewardFlags() {
        for (ach in AchievementCatalog.pastoralAchievements) {
            assertTrue("Pastoral achievement ${ach.id} must have rewardDog = true", ach.rewardDog)
            assertFalse("Pastoral achievement ${ach.id} must be free (premiumRequired = false)", ach.premiumRequired)
        }
        for (ach in AchievementCatalog.legacyAchievements) {
            assertFalse("Legacy achievement ${ach.id} must have rewardDog = false", ach.rewardDog)
        }
    }

    @Test
    fun testFindAchievementById() {
        val found = AchievementCatalog.findAchievementById("first_goal")
        assertNotNull(found)
        assertEquals("飲水新手", found!!.name)
        assertEquals("Hydration Novice", found.englishName)
        assertEquals(AchievementMetricType.FIRST_GOAL, found.metricType)
    }
}
