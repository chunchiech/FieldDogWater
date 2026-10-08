package com.andy.fielddogwater.domain.model

enum class DogRarity(val id: String, val title: String, val englishTitle: String) {
    COMMON("common", "普通", "Common"),
    RARE("rare", "稀有", "Rare"),
    EPIC("epic", "史詩", "Epic"),
    LEGENDARY("legendary", "傳奇", "Legendary")
}

/**
 * Mirrors iOS `Models/Dog.swift` -> `DogCoatColor.primaryColor` / `secondaryColor`
 * (values are the iOS float triples converted to 8-bit hex). Do not re-tint these.
 */
enum class DogCoatColor(
    val id: String,
    val title: String,
    val hexColor: String,
    val secondaryHex: String
) {
    YELLOW("yellow", "黃毛", "#E6A64D", "#F5D18C"),
    BLACK("black", "黑毛", "#333338", "#595961"),
    WHITE("white", "白毛", "#F5F2EB", "#E6E0D9"),
    SPOTTED("spotted", "花斑", "#EBE0CC", "#404047"),
    YELLOW_WHITE("yellowWhite", "黃白相間", "#E6A64D", "#FAF5EB"),
    BLACK_BACK("blackBack", "黑背黃身", "#D99442", "#2E2E33"),
    RED_BROWN("redBrown", "赤褐", "#C76638", "#E69966"),
    GRAY_WOLF("grayWolf", "灰狼色", "#8C8C94", "#4D4D52"),
    CREAM("cream", "奶油色", "#FAEBCC", "#FFFAF0"),
    TIGER_STRIPE("tigerStripe", "虎斑", "#CC8C40", "#403326")
}

enum class DogEarType(val id: String, val title: String) {
    PRICK("prick", "立耳"),
    FLOPPY("floppy", "垂耳"),
    SEMI_PRICK("semiPrick", "半立耳"),
    ROUND("round", "圓耳")
}

data class Dog(
    val id: String,
    val name: String,
    val englishName: String,
    val description: String,
    val coatColor: DogCoatColor,
    val earType: DogEarType = DogEarType.PRICK,
    val collarColorHex: String = "E74C3C",
    val rarity: DogRarity = DogRarity.COMMON,
    val isSpecialCollection: Boolean = false,
    val unlockedByDefault: Boolean = false,
    val breed: String = "田園犬",
    val features: String = ""
)

data class DogUnlockStatus(
    val dog: Dog,
    val isUnlocked: Boolean,
    val isAway: Boolean = false,
    val isCurrentCompanion: Boolean = false
)

enum class DogMood {
    SLEEPY,
    THIRSTY,
    WAKING_UP,
    PLAYFUL,
    CHEERFUL,
    EXCITED,
    FULLY_HYDRATED;

    companion object {
        /** Mirror of iOS `DogMood.from(progress:)` — six bands. */
        fun fromProgress(progress: Float): DogMood = when {
            progress >= 1.0f -> FULLY_HYDRATED
            progress >= 0.8f -> EXCITED
            progress >= 0.6f -> CHEERFUL
            progress >= 0.4f -> PLAYFUL
            progress >= 0.2f -> WAKING_UP
            else -> THIRSTY
        }
    }
}

val Dog.is3DCollectible: Boolean
    get() = isSpecialCollection || id == "dog_corgi_miniature"
