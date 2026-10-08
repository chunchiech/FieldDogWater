package com.andy.fielddogwater.domain.model

/**
 * Mirrors iOS `Models/Field.swift` -> `FieldStage`.
 * Stage names follow iOS `Localizable.xcstrings` (zh-Hant).
 */
enum class FieldStage(val title: String, val englishTitle: String) {
    WASTELAND("荒地", "Wasteland"),
    TINY_SPROUTS("小草初萌", "Tiny Sprouts"),
    GROWING_PLANTS("綠苗漸茂", "Growing Plants"),
    RICE_PADDY("青青稻田", "Rice Paddy"),
    NEAR_COMPLETE("豐盈在望", "Near Complete"),
    LUSH_PARADISE("豐收之日", "Lush Harvest");

    companion object {
        fun fromProgress(progress: Float): FieldStage {
            return when {
                progress < 0.20f -> WASTELAND
                progress < 0.40f -> TINY_SPROUTS
                progress < 0.60f -> GROWING_PLANTS
                progress < 0.80f -> RICE_PADDY
                progress < 1.0f -> NEAR_COMPLETE
                else -> LUSH_PARADISE
            }
        }
    }
}

/**
 * Mirrors iOS `Models/Field.swift` -> `FieldTheme` (8 themes).
 * Titles follow iOS `Localizable.xcstrings` (zh-Hant).
 */
enum class FieldTheme(val id: String, val title: String, val englishTitle: String) {
    PADDY("paddy", "稻田", "Paddy"),
    WHEAT("wheat", "麥浪", "Wheat"),
    TEA("tea", "茶園", "Tea Garden"),
    RIVER("river", "溪畔", "Riverside"),
    FLOWER("flower", "花海", "Flower Sea"),
    BAMBOO("bamboo", "竹林", "Bamboo"),
    ORCHARD("orchard", "果園", "Orchard"),
    TERRACE("terrace", "梯田", "Terraces")
}

data class FieldScene(
    val id: String,
    val name: String,
    val englishName: String,
    val description: String,
    val theme: FieldTheme,
    val skyColorHex: String,
    val groundColorHex: String,
    val premiumRequired: Boolean = false,
    val unlockedByDefault: Boolean = false
)
