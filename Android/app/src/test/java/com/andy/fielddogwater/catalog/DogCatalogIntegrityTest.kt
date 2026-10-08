package com.andy.fielddogwater.catalog

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Test

class DogCatalogIntegrityTest {

    private val canonicalIosRuralDogIds = listOf(
        // 6 Base Dogs
        "dog_yellow",
        "dog_black",
        "dog_white",
        "dog_spotted",
        "dog_yellow_white",
        "dog_black_back",

        // 10 Paddy & Nature Dogs
        "dog_paddy_guardian",
        "dog_mountain_scout",
        "dog_bamboo_spirit",
        "dog_creek_runner",
        "dog_tea_harvester",
        "dog_red_flame",
        "dog_tiger_brave",
        "dog_silver_wolf",
        "dog_golden_luck",
        "dog_ink_master",

        // 10 Rural Village Series
        "dog_farmhouse_bao",
        "dog_courtyard_guard",
        "dog_orchard_scent",
        "dog_grain_pile",
        "dog_morning_bark",
        "dog_sunset_path",
        "dog_firewood_cozy",
        "dog_bridge_watcher",
        "dog_lotus_sniff",
        "dog_terrace_hero",

        // 10 Four Seasons Series
        "dog_spring_sprout",
        "dog_summer_cicada",
        "dog_autumn_grain",
        "dog_winter_snow",
        "dog_rain_water",
        "dog_grain_rain",
        "dog_summer_breeze",
        "dog_autumn_dew",
        "dog_frost_fall",
        "dog_pure_bright",

        // 10 Folk Names & Characters
        "dog_er_hei",
        "dog_da_zhuang",
        "dog_pi_dan",
        "dog_san_mao",
        "dog_dou_dou",
        "dog_cui_hua",
        "dog_tie_dan",
        "dog_huan_huan",
        "dog_le_le",
        "dog_bao_zi",

        // 10 Ancient & Legendary Breeds
        "dog_xian_tian",
        "dog_nine_ear",
        "dog_liang_zhou",
        "dog_bashan_hound",
        "dog_guangxi_hound",
        "dog_shaanxi_fine",
        "dog_shandong_fine",
        "dog_hunan_wolf",
        "dog_tengchong_snow",
        "dog_guizhou_flower"
    ) + (1..49).map { "dog_rural_$it" }

    @Test
    fun testExactCounts() {
        assertEquals(106, DogCatalog.allDogs.size)
        assertEquals(105, DogCatalog.ruralDogs.size)
        assertEquals(1, DogCatalog.specialCollectionDogs.size)
    }

    @Test
    fun testExactIdMatchWithCanonicalIosCatalog() {
        assertEquals("Canonical iOS list has 105 rural dogs", 105, canonicalIosRuralDogIds.size)
        val androidRuralIds = DogCatalog.ruralDogs.map { it.id }
        assertEquals("Android rural dogs size", 105, androidRuralIds.size)
        assertEquals(
            "Android rural dog IDs must exactly match canonical iOS catalog in order and identity",
            canonicalIosRuralDogIds,
            androidRuralIds
        )
    }

    @Test
    fun testNoDuplicateIdsAcrossAllDogs() {
        val allIds = DogCatalog.allDogs.map { it.id }
        val uniqueIds = allIds.toSet()
        assertEquals("All 106 dog IDs must be unique", allIds.size, uniqueIds.size)
    }

    @Test
    fun testNoEmptyFields() {
        DogCatalog.allDogs.forEach { dog ->
            assertTrue("Dog ID must not be blank: ${dog.id}", dog.id.isNotBlank())
            assertTrue("Dog name must not be blank: ${dog.id}", dog.name.isNotBlank())
            assertTrue("Dog englishName must not be blank: ${dog.id}", dog.englishName.isNotBlank())
            assertTrue("Dog description must not be blank: ${dog.id}", dog.description.isNotBlank())
            assertTrue("Dog collarColorHex must not be blank: ${dog.id}", dog.collarColorHex.isNotBlank())
            assertTrue("Dog breed must not be blank: ${dog.id}", dog.breed.isNotBlank())
        }
    }

    @Test
    fun testSpecialCorgiIsolation() {
        val corgi = DogCatalog.corgiMiniatureDog
        assertEquals("dog_corgi_miniature", corgi.id)
        assertTrue(corgi.isSpecialCollection)
        assertTrue(corgi.unlockedByDefault)
        assertFalse(
            "Corgi must NEVER be included in rural dogs pool",
            DogCatalog.ruralDogs.any { it.id == corgi.id }
        )
    }

    @Test
    fun testProtectedDogs() {
        assertTrue(DogCatalog.isDogProtectedFromPenalty("dog_white"))
        assertTrue(DogCatalog.isDogProtectedFromPenalty("dog_yellow"))
        assertTrue(DogCatalog.isDogProtectedFromPenalty("dog_corgi_miniature"))
        assertFalse(DogCatalog.isDogProtectedFromPenalty("dog_black"))
        assertFalse(DogCatalog.isDogProtectedFromPenalty("dog_spotted"))
        assertFalse(DogCatalog.isDogProtectedFromPenalty("dog_paddy_guardian"))
    }

    @Test
    fun testFindDogByIdFallback() {
        val defaultDog = DogCatalog.findDogById(null)
        assertEquals("dog_white", defaultDog.id)

        val unknownDog = DogCatalog.findDogById("unknown_nonexistent_id")
        assertEquals("dog_white", unknownDog.id)

        val yellow = DogCatalog.findDogById("dog_yellow")
        assertEquals("dog_yellow", yellow.id)
    }
}
