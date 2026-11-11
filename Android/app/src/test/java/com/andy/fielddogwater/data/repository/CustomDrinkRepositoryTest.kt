package com.andy.fielddogwater.data.repository

import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import com.andy.fielddogwater.data.local.AppDatabase
import com.andy.fielddogwater.data.local.entity.CustomDrinkEntity
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.runBlocking
import org.junit.After
import org.junit.Assert.assertEquals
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
class CustomDrinkRepositoryTest {

    private lateinit var db: AppDatabase
    private lateinit var repository: CustomDrinkRepository

    @Before
    fun setUp() {
        val context: Context = ApplicationProvider.getApplicationContext()
        db = Room.inMemoryDatabaseBuilder(context, AppDatabase::class.java)
            .allowMainThreadQueries()
            .build()
        repository = CustomDrinkRepository(db.customDrinkDao(), Dispatchers.Unconfined)
    }

    @After
    fun tearDown() {
        db.close()
    }

    @Test
    fun testInsertAndGetCustomDrink() = runBlocking {
        val drink = CustomDrinkEntity(
            id = "custom_tea_1",
            name = "四季春金萱",
            icon = "leaf.fill",
            category = "茶飲",
            hydrationCoefficient = 0.95
        )

        repository.insertCustomDrink(drink)

        val retrieved = repository.getCustomDrinkById("custom_tea_1")
        assertNotNull(retrieved)
        assertEquals("四季春金萱", retrieved!!.name)
        assertEquals(0.95, retrieved.hydrationCoefficient, 0.001)

        val allDrinks = repository.getAllCustomDrinksSync()
        assertEquals(1, allDrinks.size)
        assertEquals("custom_tea_1", allDrinks[0].id)
    }

    @Test
    fun testUpdateCustomDrink() = runBlocking {
        val drink = CustomDrinkEntity(
            id = "custom_coffee_1",
            name = "美式咖啡",
            hydrationCoefficient = 0.90
        )
        repository.insertCustomDrink(drink)

        val updated = drink.copy(name = "特濃美式咖啡", hydrationCoefficient = 0.85)
        repository.updateCustomDrink(updated)

        val retrieved = repository.getCustomDrinkById("custom_coffee_1")
        assertNotNull(retrieved)
        assertEquals("特濃美式咖啡", retrieved!!.name)
        assertEquals(0.85, retrieved.hydrationCoefficient, 0.001)
    }

    @Test
    fun testDeleteCustomDrinkById() = runBlocking {
        val drink1 = CustomDrinkEntity(id = "drink_1", name = "飲品 1")
        val drink2 = CustomDrinkEntity(id = "drink_2", name = "飲品 2")
        repository.insertCustomDrink(drink1)
        repository.insertCustomDrink(drink2)

        assertEquals(2, repository.getAllCustomDrinksSync().size)

        repository.deleteCustomDrinkById("drink_1")

        val remaining = repository.getAllCustomDrinksSync()
        assertEquals(1, remaining.size)
        assertEquals("drink_2", remaining[0].id)
        assertNull(repository.getCustomDrinkById("drink_1"))
    }
}
