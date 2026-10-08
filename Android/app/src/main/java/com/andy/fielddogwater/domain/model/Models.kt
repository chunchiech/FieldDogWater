package com.andy.fielddogwater.domain.model

data class DogItem(
    val id: String,
    val name: String,
    val description: String,
    val isPremium: Boolean = false,
    val isUnlocked: Boolean = false
)

data class FieldItem(
    val id: String,
    val name: String,
    val description: String,
    val isPremium: Boolean = false
)

data class DrinkItem(
    val id: String,
    val name: String,
    val englishName: String = "",
    /** iOS SF Symbol name — kept as the canonical icon key so parity is auditable. */
    val iconKey: String = "drop.fill",
    val hydrationFactor: Double = 1.0,
    val colorHex: String = "#3498DB",
    val isDefault: Boolean = true
)
