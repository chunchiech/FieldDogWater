package com.andy.fielddogwater.catalog

import com.andy.fielddogwater.domain.model.DrinkCategory
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Test

class DrinkCatalogTest {

    @Test
    fun testDrinkCatalogCountsAndStructure() {
        assertEquals(6, DrinkCatalog.freeDrinks.size)
        assertEquals(114, DrinkCatalog.proDrinks.size)
        assertEquals(120, DrinkCatalog.allDrinks.size)
    }

    @Test
    fun testDrinkIdsAreUniqueAndNonEmpty() {
        val ids = DrinkCatalog.allDrinks.map { it.id }
        assertEquals(120, ids.size)
        val uniqueIds = ids.toSet()
        assertEquals("All 120 drinks must have unique IDs", 120, uniqueIds.size)

        for (drink in DrinkCatalog.allDrinks) {
            assertTrue("Drink ID must not be blank", drink.id.isNotBlank())
            assertTrue("Chinese name must not be blank for ${drink.id}", drink.name.isNotBlank())
            assertTrue("English name must not be blank for ${drink.id}", drink.englishName.isNotBlank())
            assertTrue("Icon key must not be blank for ${drink.id}", drink.iconKey.isNotBlank())
            assertTrue("Description must not be blank for ${drink.id}", drink.description.isNotBlank())
            assertTrue("English description must not be blank for ${drink.id}", drink.englishDescription.isNotBlank())
            assertTrue("Color hex must start with # for ${drink.id}", drink.colorHex.startsWith("#"))
            assertTrue("Hydration factor must be positive for ${drink.id}", drink.hydrationFactor > 0.0)
            assertTrue("Hydration factor must be <= 1.20 for ${drink.id}", drink.hydrationFactor <= 1.20)
        }
    }

    @Test
    fun testFreeAndProDistinction() {
        for (drink in DrinkCatalog.freeDrinks) {
            assertTrue("${drink.id} should be default", drink.isDefault)
            assertFalse("${drink.id} should not require premium", drink.premiumRequired)
        }

        for (drink in DrinkCatalog.proDrinks) {
            assertFalse("${drink.id} should not be default", drink.isDefault)
            assertTrue("${drink.id} should require premium", drink.premiumRequired)
        }
    }

    @Test
    fun testCategoryCoverage() {
        val categories = DrinkCatalog.allDrinks.map { it.category }.toSet()
        // Should cover all standard non-custom categories
        assertTrue(categories.contains(DrinkCategory.WATER))
        assertTrue(categories.contains(DrinkCategory.TEA))
        assertTrue(categories.contains(DrinkCategory.COFFEE))
        assertTrue(categories.contains(DrinkCategory.DAIRY))
        assertTrue(categories.contains(DrinkCategory.JUICE))
        assertTrue(categories.contains(DrinkCategory.SPARKLING))
        assertTrue(categories.contains(DrinkCategory.SPORTS))
        assertTrue(categories.contains(DrinkCategory.HERBAL))
        assertTrue(categories.contains(DrinkCategory.SPECIALTY))
    }

    @Test
    fun testEffectiveHydrationCalculationMatchesIOS() {
        // Water: 500ml * 1.0 = 500.0ml
        assertEquals(500.0, DrinkCatalog.effectiveHydration(500.0, "water"), 0.001)

        // Tea: 300ml * 0.95 = 285.0ml
        assertEquals(285.0, DrinkCatalog.effectiveHydration(300.0, "tea"), 0.001)

        // Black Coffee: 250ml * 0.85 = 212.5ml
        assertEquals(212.5, DrinkCatalog.effectiveHydration(250.0, "coffee"), 0.001)

        // Milk: 200ml * 0.90 = 180.0ml
        assertEquals(180.0, DrinkCatalog.effectiveHydration(200.0, "milk"), 0.001)

        // Fruit Juice: 300ml * 0.88 = 264.0ml
        assertEquals(264.0, DrinkCatalog.effectiveHydration(300.0, "juice"), 0.001)

        // BCAA Drink: 500ml * 0.94 = 470.0ml
        assertEquals(470.0, DrinkCatalog.effectiveHydration(500.0, "bcaa_drink"), 0.001)

        // Kombucha: 350ml * 0.93 = 325.5ml
        assertEquals(325.5, DrinkCatalog.effectiveHydration(350.0, "kombucha"), 0.001)

        // Fallback for null / unknown id defaults to water (1.0 factor)
        assertEquals(400.0, DrinkCatalog.effectiveHydration(400.0, null), 0.001)
        assertEquals(400.0, DrinkCatalog.effectiveHydration(400.0, "non_existent_drink"), 0.001)
    }

    @Test
    fun testFindDrinkById() {
        val water = DrinkCatalog.findDrinkById("water")
        assertEquals("water", water.id)
        assertEquals("白開水", water.name)
        assertEquals("Water", water.englishName)

        val tea = DrinkCatalog.findDrinkById("tea")
        assertEquals("tea", tea.id)

        val fallback = DrinkCatalog.findDrinkById("unknown_12345")
        assertEquals("water", fallback.id)
    }

    @Test
    fun testIsValidId() {
        assertTrue(DrinkCatalog.isValidId("water"))
        assertTrue(DrinkCatalog.isValidId("tea"))
        assertTrue(DrinkCatalog.isValidId("lemon_water"))
        assertTrue(DrinkCatalog.isValidId("thai_milk_tea"))
        assertFalse(DrinkCatalog.isValidId("magic_potion"))
        assertFalse(DrinkCatalog.isValidId(null))
    }
}
