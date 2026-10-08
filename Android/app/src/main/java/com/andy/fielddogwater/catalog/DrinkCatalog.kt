package com.andy.fielddogwater.catalog

import android.content.Context
import com.andy.fielddogwater.domain.model.DrinkItem

/**
 * Mirrors iOS `Models/DrinkCatalog.swift` -> `DrinkCatalog.freeDrinks`.
 *
 * Order, names, icon keys (SF Symbols) and hydration coefficients are taken
 * directly from the iOS source of truth. Do not re-order or re-value these
 * without checking iOS first.
 *
 * Display names are resolved from string resources at runtime so they localise
 * properly for the current device/app locale.
 */
object DrinkCatalog {
    private var cachedDrinks: List<DrinkItem>? = null

    fun getDrinks(context: Context): List<DrinkItem> {
        if (cachedDrinks == null) {
            cachedDrinks = buildDrinks(context)
        }
        return cachedDrinks!!
    }

    private fun buildDrinks(context: Context): List<DrinkItem> {
        val res = context.resources
        return listOf(
            DrinkItem(
                id = "water",
                name = res.getString(com.andy.fielddogwater.R.string.drink_name_water),
                englishName = "Water",
                iconKey = "drop.fill",
                hydrationFactor = 1.0,
                colorHex = "#3498DB",
                isDefault = true
            ),
            DrinkItem(
                id = "sparkling_water",
                name = res.getString(com.andy.fielddogwater.R.string.drink_name_sparkling_water),
                englishName = "Sparkling Water",
                iconKey = "bubbles.and.sparkles.fill",
                hydrationFactor = 0.98,
                colorHex = "#5DADE2",
                isDefault = true
            ),
            DrinkItem(
                id = "tea",
                name = res.getString(com.andy.fielddogwater.R.string.drink_name_tea),
                englishName = "Tea",
                iconKey = "leaf.fill",
                hydrationFactor = 0.95,
                colorHex = "#52BE80",
                isDefault = true
            ),
            DrinkItem(
                id = "coffee",
                name = res.getString(com.andy.fielddogwater.R.string.drink_name_coffee),
                englishName = "Black Coffee",
                iconKey = "cup.and.saucer.fill",
                hydrationFactor = 0.85,
                colorHex = "#795548",
                isDefault = true
            ),
            DrinkItem(
                id = "milk",
                name = res.getString(com.andy.fielddogwater.R.string.drink_name_milk),
                englishName = "Milk",
                iconKey = "waterbottle.fill",
                hydrationFactor = 0.90,
                colorHex = "#ECEFF1",
                isDefault = true
            ),
            DrinkItem(
                id = "juice",
                name = res.getString(com.andy.fielddogwater.R.string.drink_name_juice),
                englishName = "Fruit Juice",
                iconKey = "wineglass.fill",
                hydrationFactor = 0.88,
                colorHex = "#FFA726",
                isDefault = true
            )
        )
    }

    fun drink(context: Context, id: String?): DrinkItem =
        getDrinks(context).firstOrNull { it.id == id } ?: getDrinks(context).first()

    /** Check if a drink ID is valid without requiring Context. */
    fun isValidId(id: String?): Boolean = id != null && listOf("water", "sparkling_water", "tea", "coffee", "milk", "juice").contains(id)
}
