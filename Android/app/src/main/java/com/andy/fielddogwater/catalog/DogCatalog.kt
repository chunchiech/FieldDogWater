package com.andy.fielddogwater.catalog

import com.andy.fielddogwater.domain.model.Dog
import com.andy.fielddogwater.domain.model.DogCoatColor
import com.andy.fielddogwater.domain.model.DogEarType
import com.andy.fielddogwater.domain.model.DogRarity

object DogCatalog {

    val defaultYellowDog = Dog(
        id = "dog_yellow",
        name = "大黃 (旺財)",
        englishName = "Wang Chai (Yellow Dog)",
        description = "經典的台灣本土田園黃狗，忠誠溫順，總是守在院子門口搖著尾巴歡迎你喝水。",
        coatColor = DogCoatColor.YELLOW,
        earType = DogEarType.PRICK,
        collarColorHex = "E74C3C",
        rarity = DogRarity.COMMON,
        unlockedByDefault = false,
        features = "忠誠溫順、熱情搖尾、守護院門"
    )

    val littleBlackDog = Dog(
        id = "dog_black",
        name = "小黑 (黑旋風)",
        englishName = "Little Black",
        description = "全身烏黑亮麗，眼神機靈，步伐矯健，是看家護院與田野巡邏的第一好手。",
        coatColor = DogCoatColor.BLACK,
        earType = DogEarType.SEMI_PRICK,
        collarColorHex = "3498DB",
        rarity = DogRarity.COMMON,
        unlockedByDefault = false,
        features = "眼神機靈、步伐矯健、忠心可靠"
    )

    val littleWhiteDog = Dog(
        id = "dog_white",
        name = "小白 (雲朵)",
        englishName = "Little White",
        description = "毛色如冬日初雪般純淨，性格安靜黏人，喜歡趴在田埂邊曬太陽看你補水。",
        coatColor = DogCoatColor.WHITE,
        earType = DogEarType.FLOPPY,
        collarColorHex = "2ECC71",
        rarity = DogRarity.COMMON,
        unlockedByDefault = true,
        features = "雪白如雲、安靜黏人、暖心陪伴"
    )

    val spottedDog = Dog(
        id = "dog_spotted",
        name = "花花 (斑斑)",
        englishName = "Hua Hua (Spotted)",
        description = "黑白相間的可愛花斑犬，充滿好奇心，最喜歡在稻田旁抓蝴蝶。",
        coatColor = DogCoatColor.SPOTTED,
        earType = DogEarType.PRICK,
        collarColorHex = "F39C12",
        rarity = DogRarity.COMMON,
        unlockedByDefault = false,
        features = "黑白花斑、活潑好奇、喜追彩蝶"
    )

    val yellowWhiteDog = Dog(
        id = "dog_yellow_white",
        name = "阿黃 (四蹄踏雪)",
        englishName = "Ah Huang",
        description = "黃身白肚白腳踝，古人稱『四蹄踏雪』，帶來吉祥與好運的好夥伴。",
        coatColor = DogCoatColor.YELLOW_WHITE,
        earType = DogEarType.PRICK,
        collarColorHex = "9B59B6",
        rarity = DogRarity.RARE,
        unlockedByDefault = false,
        features = "四蹄踏雪、黃身白肚、招財吉祥"
    )

    val blackBackDog = Dog(
        id = "dog_black_back",
        name = "黑將軍 (黑背)",
        englishName = "General Black-Back",
        description = "背部黑亮如鞍，四肢黃褐如鐵，威風凜凜的山林守護者。",
        coatColor = DogCoatColor.BLACK_BACK,
        earType = DogEarType.PRICK,
        collarColorHex = "C0392B",
        rarity = DogRarity.RARE,
        unlockedByDefault = false,
        features = "鞍狀黑背、四肢如鐵、威風凜凜"
    )

    val baseFreeDogs: List<Dog> = listOf(
        defaultYellowDog,
        littleBlackDog,
        littleWhiteDog,
        spottedDog,
        yellowWhiteDog,
        blackBackDog
    )

    // Special Miniature Corgi (特殊展示犬，始終免費可用，獨立於一般田園犬)
    val corgiMiniatureDog = Dog(
        id = "dog_corgi_miniature",
        name = "柯基小福",
        englishName = "Xiao Fu the Corgi",
        description = "住在兩層樓豪華微縮狗屋裡的柯基小福，短腿長身大立耳，溫暖親人，是最高品質的特殊展示犬。",
        coatColor = DogCoatColor.YELLOW_WHITE,
        earType = DogEarType.PRICK,
        collarColorHex = "E67E22",
        rarity = DogRarity.LEGENDARY,
        isSpecialCollection = true,
        unlockedByDefault = true,
        breed = "柯基犬",
        features = "短腿、長身、大立耳、溫暖親人"
    )

    val specialCollectionDogs: List<Dog> = listOf(corgiMiniatureDog)

    // 105 隻一般田園犬
    val ruralDogs: List<Dog> = generateRuralDogs()

    val rewardDogs: List<Dog> get() = ruralDogs

    // 完整名錄：105 隻一般田園犬 + 1 隻特殊柯基 = 106 隻
    val allDogs: List<Dog> = ruralDogs + specialCollectionDogs

    fun findDogById(id: String?): Dog {
        if (id == null) return littleWhiteDog
        return allDogs.find { it.id == id } ?: littleWhiteDog
    }

    fun isSpecialCollection(id: String): Boolean {
        return specialCollectionDogs.any { it.id == id }
    }

    /**
     * Returns remaining unlock candidates from the rural dogs pool.
     * Corgi is in specialCollectionDogs and is NEVER included.
     */
    fun getRemainingUnlockableDogs(unlockedDogIds: Set<String>): List<Dog> {
        return ruralDogs.filter { !unlockedDogIds.contains(it.id) }
    }

    /**
     * Returns the next dog candidate for encounter.
     * Returns null if all rural dogs have already been unlocked.
     */
    fun getNextEncounterDog(unlockedDogIds: Set<String>): Dog? {
        return getRemainingUnlockableDogs(unlockedDogIds).firstOrNull()
    }

    private fun generateRuralDogs(): List<Dog> {
        val dogs = mutableListOf<Dog>()
        dogs.addAll(baseFreeDogs)

        val dogNames = listOf(
            Triple("dog_paddy_guardian", "稻田守護犬", "守護金黃稻穗的小管家") to Quad(DogCoatColor.YELLOW, DogEarType.PRICK, DogRarity.RARE, "Paddy Guardian"),
            Triple("dog_mountain_scout", "山村巡山犬", "翻山越嶺的矯健身手") to Quad(DogCoatColor.BLACK_BACK, DogEarType.PRICK, DogRarity.EPIC, "Mountain Scout"),
            Triple("dog_bamboo_spirit", "竹林小隱犬", "隱居青翠竹林的靈巧小狗") to Quad(DogCoatColor.CREAM, DogEarType.FLOPPY, DogRarity.RARE, "Bamboo Spirit"),
            Triple("dog_creek_runner", "溪畔踏水犬", "最愛在清澈小溪戲水") to Quad(DogCoatColor.YELLOW_WHITE, DogEarType.SEMI_PRICK, DogRarity.RARE, "Creek Runner"),
            Triple("dog_tea_harvester", "茶山採茶犬", "漫步在雲霧茶園的清香夥伴") to Quad(DogCoatColor.YELLOW, DogEarType.FLOPPY, DogRarity.RARE, "Tea Harvester"),
            Triple("dog_red_flame", "赤焰赤犬", "毛色如秋楓赤火般耀眼") to Quad(DogCoatColor.RED_BROWN, DogEarType.PRICK, DogRarity.EPIC, "Red Flame Dog"),
            Triple("dog_tiger_brave", "虎斑威威", "虎斑紋路霸氣威武") to Quad(DogCoatColor.TIGER_STRIPE, DogEarType.PRICK, DogRarity.EPIC, "Tiger Stripe Brave"),
            Triple("dog_silver_wolf", "銀霜灰犬", "毛如寒冬白霜，機敏冷靜") to Quad(DogCoatColor.GRAY_WOLF, DogEarType.PRICK, DogRarity.EPIC, "Silver Wolf"),
            Triple("dog_golden_luck", "金寶 (金元寶)", "傳說中帶來豐收金穗的祥瑞靈犬") to Quad(DogCoatColor.YELLOW, DogEarType.ROUND, DogRarity.LEGENDARY, "Golden Fortune"),
            Triple("dog_ink_master", "水墨太極", "身帶水墨太極圖騰的神犬") to Quad(DogCoatColor.SPOTTED, DogEarType.SEMI_PRICK, DogRarity.LEGENDARY, "Ink Master"),

            Triple("dog_farmhouse_bao", "農家福寶", "農家院子裡最討喜的小胖墩") to Quad(DogCoatColor.YELLOW_WHITE, DogEarType.FLOPPY, DogRarity.COMMON, "Farmhouse Bao"),
            Triple("dog_courtyard_guard", "老宅守院犬", "無論颳風下雨都忠心耿耿") to Quad(DogCoatColor.BLACK, DogEarType.PRICK, DogRarity.COMMON, "Courtyard Guard"),
            Triple("dog_orchard_scent", "果園飄香犬", "守護滿園成熟紅蘋果") to Quad(DogCoatColor.CREAM, DogEarType.SEMI_PRICK, DogRarity.RARE, "Orchard Dog"),
            Triple("dog_grain_pile", "穀堆捉迷藏", "最喜歡鑽進曬穀場的草堆") to Quad(DogCoatColor.YELLOW, DogEarType.ROUND, DogRarity.COMMON, "Grain Pile Dog"),
            Triple("dog_morning_bark", "晨曦叫晨犬", "天剛破曉就提醒你喝水") to Quad(DogCoatColor.YELLOW_WHITE, DogEarType.PRICK, DogRarity.COMMON, "Morning Bark Dog"),
            Triple("dog_sunset_path", "暮色歸途", "夕陽下拉長身影迎主人歸來") to Quad(DogCoatColor.RED_BROWN, DogEarType.FLOPPY, DogRarity.RARE, "Sunset Path Dog"),
            Triple("dog_firewood_cozy", "柴火烤暖犬", "冬夜圍在柴火灶旁取暖") to Quad(DogCoatColor.BLACK_BACK, DogEarType.SEMI_PRICK, DogRarity.COMMON, "Firewood Dog"),
            Triple("dog_bridge_watcher", "石橋望水犬", "坐在百年石拱橋上看流水") to Quad(DogCoatColor.GRAY_WOLF, DogEarType.PRICK, DogRarity.RARE, "Stone Bridge Watcher"),
            Triple("dog_lotus_sniff", "荷塘嗅荷犬", "夏日清晨在荷花池旁嗅花香") to Quad(DogCoatColor.WHITE, DogEarType.FLOPPY, DogRarity.RARE, "Lotus Dog"),
            Triple("dog_terrace_hero", "梯田小飛俠", "層層梯田間靈活跳躍") to Quad(DogCoatColor.YELLOW, DogEarType.PRICK, DogRarity.RARE, "Terrace Hero"),

            Triple("dog_spring_sprout", "春分青芽犬", "迎春花開時綻放笑臉") to Quad(DogCoatColor.CREAM, DogEarType.PRICK, DogRarity.RARE, "Spring Sprout"),
            Triple("dog_summer_cicada", "夏至鳴蟬犬", "樹蔭下吐著舌頭乘涼") to Quad(DogCoatColor.YELLOW_WHITE, DogEarType.FLOPPY, DogRarity.RARE, "Summer Cicada"),
            Triple("dog_autumn_grain", "秋分金穗犬", "在熟透的麥浪中奔跑") to Quad(DogCoatColor.YELLOW, DogEarType.PRICK, DogRarity.EPIC, "Autumn Grain"),
            Triple("dog_winter_snow", "冬至踏雪犬", "雪地裡留下一串串梅花腳印") to Quad(DogCoatColor.WHITE, DogEarType.SEMI_PRICK, DogRarity.EPIC, "Winter Snow"),
            Triple("dog_rain_water", "雨水甘露犬", "潤物無聲的春雨小精靈") to Quad(DogCoatColor.YELLOW_WHITE, DogEarType.FLOPPY, DogRarity.RARE, "Rain Dew Dog"),
            Triple("dog_grain_rain", "穀雨初晴", "採茶時節最歡樂的小跟班") to Quad(DogCoatColor.CREAM, DogEarType.PRICK, DogRarity.RARE, "Grain Rain Dog"),
            Triple("dog_summer_breeze", "小暑荷風", "晚風吹過荷塘送清涼") to Quad(DogCoatColor.SPOTTED, DogEarType.FLOPPY, DogRarity.RARE, "Summer Breeze"),
            Triple("dog_autumn_dew", "白露凝晶", "草葉凝露時清晨散步") to Quad(DogCoatColor.GRAY_WOLF, DogEarType.PRICK, DogRarity.EPIC, "Autumn Dew"),
            Triple("dog_frost_fall", "霜降楓紅", "滿山紅葉中的小小火苗") to Quad(DogCoatColor.RED_BROWN, DogEarType.PRICK, DogRarity.EPIC, "Frost Fall"),
            Triple("dog_pure_bright", "清明柳綠", "河畔嫩柳隨風搖曳") to Quad(DogCoatColor.WHITE, DogEarType.ROUND, DogRarity.RARE, "Pure Bright"),

            Triple("dog_er_hei", "二黑子", "村頭力氣最大的黑狗") to Quad(DogCoatColor.BLACK, DogEarType.PRICK, DogRarity.COMMON, "Er Hei"),
            Triple("dog_da_zhuang", "大壯", "敦厚結實，最愛吃甘藷") to Quad(DogCoatColor.YELLOW, DogEarType.SEMI_PRICK, DogRarity.COMMON, "Da Zhuang"),
            Triple("dog_pi_dan", "皮蛋", "鬼靈精怪，總愛藏骨頭") to Quad(DogCoatColor.SPOTTED, DogEarType.FLOPPY, DogRarity.COMMON, "Century Egg Dog"),
            Triple("dog_san_mao", "三毛", "頭頂三撮小白毛，呆萌可愛") to Quad(DogCoatColor.YELLOW_WHITE, DogEarType.ROUND, DogRarity.COMMON, "San Mao"),
            Triple("dog_dou_dou", "豆豆", "圓滾滾小身板像顆大黃豆") to Quad(DogCoatColor.CREAM, DogEarType.FLOPPY, DogRarity.COMMON, "Dou Dou"),
            Triple("dog_cui_hua", "翠花", "戴著紅領巾的村花狗狗") to Quad(DogCoatColor.SPOTTED, DogEarType.FLOPPY, DogRarity.RARE, "Cui Hua"),
            Triple("dog_tie_dan", "鐵蛋", "結實耐摔，跑得比風還快") to Quad(DogCoatColor.BLACK_BACK, DogEarType.PRICK, DogRarity.COMMON, "Tie Dan"),
            Triple("dog_huan_huan", "歡歡", "見到誰都瘋狂搖尾巴") to Quad(DogCoatColor.YELLOW, DogEarType.SEMI_PRICK, DogRarity.COMMON, "Huan Huan"),
            Triple("dog_le_le", "樂樂", "整天笑瞇瞇，脾氣最好") to Quad(DogCoatColor.WHITE, DogEarType.FLOPPY, DogRarity.COMMON, "Le Le"),
            Triple("dog_bao_zi", "肉包子", "臉頰胖乎乎像熱騰騰的大肉包") to Quad(DogCoatColor.CREAM, DogEarType.ROUND, DogRarity.RARE, "Meat Bao"),

            // Ancient & Legendary Breeds (古代名犬傳說)
            Triple("dog_xian_tian", "哮天后裔", "體態如豹，神威凜凜") to Quad(DogCoatColor.BLACK, DogEarType.PRICK, DogRarity.LEGENDARY, "Celestial Hound"),
            Triple("dog_nine_ear", "九耳靈犬", "傳說耳聽八方，預知豐年") to Quad(DogCoatColor.RED_BROWN, DogEarType.PRICK, DogRarity.LEGENDARY, "Nine-Eared Hound"),
            Triple("dog_liang_zhou", "涼州玉犬", "絲路傳奇名犬，溫潤如白玉") to Quad(DogCoatColor.WHITE, DogEarType.PRICK, DogRarity.EPIC, "Liangzhou Jade Dog"),
            Triple("dog_bashan_hound", "巴山獵犬", "巴蜀崇山峻嶺間的矯捷獵手") to Quad(DogCoatColor.TIGER_STRIPE, DogEarType.PRICK, DogRarity.EPIC, "Bashan Hound"),
            Triple("dog_guangxi_hound", "廣西土獵", "耐力驚人，速度如電") to Quad(DogCoatColor.YELLOW, DogEarType.PRICK, DogRarity.EPIC, "Guangxi Hunter"),
            Triple("dog_shaanxi_fine", "細犬追風", "線條極致流暢的古代疾速細犬") to Quad(DogCoatColor.CREAM, DogEarType.FLOPPY, DogRarity.EPIC, "Breeze Chaser"),
            Triple("dog_shandong_fine", "山東細犬", "名畫《十駿犬》中的同款名犬") to Quad(DogCoatColor.YELLOW_WHITE, DogEarType.FLOPPY, DogRarity.EPIC, "Shandong Xi Dog"),
            Triple("dog_hunan_wolf", "湖南狼青", "眼神如炬，威風赫赫") to Quad(DogCoatColor.GRAY_WOLF, DogEarType.PRICK, DogRarity.EPIC, "Hunan Wolf-Coat"),
            Triple("dog_tengchong_snow", "騰衝雪犬", "滇西雪山守護者") to Quad(DogCoatColor.WHITE, DogEarType.PRICK, DogRarity.EPIC, "Tengchong Snow Dog"),
            Triple("dog_guizhou_flower", "下司花犬", "雲貴高原珍寶，忠勇雙全") to Quad(DogCoatColor.SPOTTED, DogEarType.PRICK, DogRarity.LEGENDARY, "Xiasi Flower Hound")
        )

        for (item in dogNames) {
            val (id, name, desc) = item.first
            val (coat, ear, rarity, enName) = item.second
            val collarColor = if (rarity == DogRarity.LEGENDARY) "F1C40F" else if (rarity == DogRarity.EPIC) "9B59B6" else "E67E22"
            dogs.add(
                Dog(
                    id = id,
                    name = name,
                    englishName = enName,
                    description = desc,
                    coatColor = coat,
                    earType = ear,
                    collarColorHex = collarColor,
                    rarity = rarity,
                    features = featuresForDog(id)
                )
            )
        }

        // Procedural generation up to 105 general rural dogs
        val prefixes = listOf("小", "阿", "大", "老", "金", "玉", "飛", "青", "雲", "鄉", "春", "夏", "秋", "冬", "山", "水", "田", "野", "福", "祿")
        val suffixes = listOf("汪", "財", "福", "寶", "順", "喜", "勇", "健", "歡", "慶", "瑞", "安", "平", "泰", "富", "貴", "龍", "虎", "豹", "星")
        val enPrefixes = listOf("Lucky", "Buddy", "Rusty", "Rocky", "Sunny", "Cookie", "Milo", "Toby", "Buster", "Bruno", "Coco", "Sparky", "Archie", "Teddy", "Finn", "Leo", "Ollie", "Jasper", "Dexter", "Benny")
        val enSuffixes = listOf("Bao", "Wang", "Joy", "Star", "Fawn", "Dash", "Scout", "Hero", "Ranger", "Rover", "Pip", "Beau", "Champ", "Duke", "Bear", "Shadow", "Sammy", "Patch", "Chief", "Ziggy")

        var counter = 1
        while (dogs.size < 105) {
            val pIndex = counter % prefixes.size
            val sIndex = (counter * 3) % suffixes.size
            val coat = DogCoatColor.entries[counter % DogCoatColor.entries.size]
            val ear = DogEarType.entries[counter % DogEarType.entries.size]
            val rarity = if (counter % 10 == 0) DogRarity.LEGENDARY
            else if (counter % 4 == 0) DogRarity.EPIC
            else if (counter % 2 == 0) DogRarity.RARE
            else DogRarity.COMMON

            val id = "dog_rural_$counter"
            val dogName = "${prefixes[pIndex]}${suffixes[sIndex]} (${coat.title})"
            val enName = "${enPrefixes[pIndex % enPrefixes.size]} ${enSuffixes[sIndex % enSuffixes.size]} (${coat.name})"

            dogs.add(
                Dog(
                    id = id,
                    name = dogName,
                    englishName = enName,
                    description = "來自鄉間田野的可愛夥伴，每天期待與你一起喝水打卡！",
                    coatColor = coat,
                    earType = ear,
                    collarColorHex = "3498DB",
                    rarity = rarity,
                    features = featuresForDog(id)
                )
            )
            counter++
        }

        return dogs
    }

    fun isDogProtectedFromPenalty(dogId: String): Boolean {
        return dogId == littleWhiteDog.id || dogId == defaultYellowDog.id || isSpecialCollection(dogId)
    }

    fun featuresForDog(id: String): String {
        return when (id) {
            "dog_yellow" -> "忠誠溫順、熱情搖尾、守護院門"
            "dog_black" -> "眼神機靈、步伐矯健、忠心可靠"
            "dog_white" -> "雪白如雲、安靜黏人、暖心陪伴"
            "dog_spotted" -> "黑白花斑、活潑好奇、喜追彩蝶"
            "dog_yellow_white" -> "四蹄踏雪、黃身白肚、招財吉祥"
            "dog_black_back" -> "鞍狀黑背、四肢如鐵、威風凜凜"
            "dog_paddy_guardian" -> "守望金穗、驅趕麻雀、勤勞忠懇"
            "dog_creek_runner" -> "喜愛戲水、踏水輕盈、清涼活潑"
            "dog_farmhouse_bao" -> "體型圓滾、親人討喜、憨厚可愛"
            "dog_courtyard_guard" -> "風雨無阻、守護家門、沉穩忠誠"
            "dog_grain_pile" -> "愛鑽草堆、捉迷藏高手、頑皮靈巧"
            "dog_morning_bark" -> "破曉啼聲、準時催醒、活力充沛"
            "dog_er_hei" -> "力大無窮、奔跑如飛、淳樸熱情"
            "dog_da_zhuang" -> "骨骼粗壯、敦厚結實、熱愛地瓜"
            "dog_pi_dan" -> "鬼靈精怪、愛藏骨頭、眼珠靈動"
            "dog_san_mao" -> "頭頂三撮白毛、呆萌純真、惹人憐愛"
            "dog_dou_dou" -> "身如黃豆、步態搖擺、親切黏人"
            "dog_tie_dan" -> "結實耐摔、速度飛快、勇敢無畏"
            "dog_huan_huan" -> "尾巴搖個不停、見人就笑、樂觀陽光"
            "dog_le_le" -> "眉開眼笑、溫和沉著、脾氣最好"
            "dog_bao_zi" -> "雙頰圓潤飽滿、手感軟萌、溫暖療癒"
            "dog_corgi_miniature" -> "短腿、長身、大立耳、溫暖親人"
            else -> "活潑忠誠、天性樂觀、陪伴左右"
        }
    }

    private data class Quad<A, B, C, D>(val first: A, val second: B, val third: C, val fourth: D)
}
