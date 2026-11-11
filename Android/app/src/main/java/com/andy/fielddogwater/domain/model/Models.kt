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

enum class DrinkCategory(
    val id: String,
    val title: String,
    val englishTitle: String,
    val iconKey: String
) {
    WATER("water", "水與浸泡水", "Water & Infusions", "drop.fill"),
    TEA("tea", "茶飲", "Tea", "leaf.fill"),
    COFFEE("coffee", "咖啡", "Coffee", "cup.and.saucer.fill"),
    DAIRY("dairy", "乳品與植物奶", "Dairy & Plant-Based", "waterbottle.fill"),
    JUICE("juice", "蔬果汁", "Fruit & Veggie Juice", "wineglass.fill"),
    SPARKLING("sparkling", "氣泡飲與蘇打", "Sparkling & Soda", "bubbles.and.sparkles.fill"),
    SPORTS("sports", "運動與機能", "Sports & Energy", "bolt.heart.fill"),
    HERBAL("herbal", "草本養生", "Herbal & Wellness", "sparkles"),
    SPECIALTY("specialty", "特色與甜飲", "Specialty", "star.fill"),
    CUSTOM("custom", "自訂飲品", "Custom Drink", "pencil.circle.fill");

    fun getDisplayTitle(isEnglish: Boolean = false): String {
        return if (isEnglish && englishTitle.isNotBlank()) englishTitle else title
    }

    companion object {
        fun fromId(id: String): DrinkCategory {
            return entries.firstOrNull { it.id == id } ?: WATER
        }
    }
}

data class DrinkItem(
    val id: String,
    val name: String,
    val englishName: String = "",
    /** iOS SF Symbol name — kept as the canonical icon key so parity is auditable. */
    val iconKey: String = "drop.fill",
    val category: DrinkCategory = DrinkCategory.WATER,
    val hydrationFactor: Double = 1.0,
    val colorHex: String = "#3498DB",
    val isDefault: Boolean = true,
    val premiumRequired: Boolean = !isDefault,
    val description: String = "",
    val englishDescription: String = ""
) {
    fun getDisplayName(isEnglish: Boolean = false): String {
        return if (isEnglish && englishName.isNotBlank()) englishName else name
    }
}
