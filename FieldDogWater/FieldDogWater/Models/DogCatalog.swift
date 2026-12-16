//
//  DogCatalog.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public struct DogCatalog {
    
    // Default Free Dogs
    public static let defaultYellowDog = Dog(
        id: "dog_yellow",
        name: "大黃 (旺財)",
        englishName: "Wang Chai (Yellow Dog)",
        description: "經典的台灣本土田園黃狗，忠誠溫順，總是守在院子門口搖著尾巴歡迎你喝水。",
        englishDescription: "A classic Chinese village dog—loyal and gentle, always waiting by the gate to welcome you to drink some water.",
        coatColor: .yellow,
        earType: .prick,
        collarColorHex: "E74C3C",
        rarity: .common,
        premiumRequired: false,
        unlockedByDefault: false,
        features: "忠誠溫順、熱情搖尾、守護院門",
        englishFeatures: "Loyal and gentle, enthusiastic tail-wagger, faithful gate guardian"
    )
    
    public static let littleBlackDog = Dog(
        id: "dog_black",
        name: "小黑 (黑旋風)",
        englishName: "Little Black",
        description: "全身烏黑亮麗，眼神機靈，步伐矯健，是看家護院與田野巡邏的第一好手。",
        englishDescription: "Sleek and alert with a shiny black coat, this agile pup is the top guardian and patroller of the fields.",
        coatColor: .black,
        earType: .semiPrick,
        collarColorHex: "3498DB",
        rarity: .common,
        premiumRequired: false,
        unlockedByDefault: false,
        features: "眼神機靈、步伐矯健、忠心可靠",
        englishFeatures: "Alert eyes, agile steps, and loyal companionship"
    )
    
    public static let littleWhiteDog = Dog(
        id: "dog_white",
        name: "小白 (雲朵)",
        englishName: "Little White",
        description: "毛色如冬日初雪般純淨，性格安靜黏人，喜歡趴在田埂邊曬太陽看你補水。",
        englishDescription: "Pure and snowy white, this gentle companion loves lounging in the sun along the ridge watching you hydrate.",
        coatColor: .white,
        earType: .floppy,
        collarColorHex: "2ECC71",
        rarity: .common,
        premiumRequired: false,
        unlockedByDefault: true,
        features: "雪白如雲、安靜黏人、暖心陪伴",
        englishFeatures: "Snowy white coat, quiet and affectionate, heartwarming companion"
    )
    
    public static let spottedDog = Dog(
        id: "dog_spotted",
        name: "花花 (斑斑)",
        englishName: "Hua Hua (Spotted)",
        description: "黑白相間的可愛花斑犬，充滿好奇心，最喜歡在稻田旁抓蝴蝶。",
        englishDescription: "An adorable black-and-white spotted pup full of curiosity, always chasing butterflies by the rice paddies.",
        coatColor: .spotted,
        earType: .prick,
        collarColorHex: "F39C12",
        rarity: .common,
        premiumRequired: false,
        unlockedByDefault: false,
        features: "黑白花斑、活潑好奇、喜追彩蝶",
        englishFeatures: "Spotted black and white, playful and curious, loves chasing butterflies"
    )
    
    public static let yellowWhiteDog = Dog(
        id: "dog_yellow_white",
        name: "阿黃 (四蹄踏雪)",
        englishName: "Ah Huang",
        description: "黃身白肚白腳踝，古人稱『四蹄踏雪』，帶來吉祥與好運的好夥伴。",
        englishDescription: "Golden coat with white paws and chest—traditionally known as 'snow-stepping paws', bringing good luck and joy.",
        coatColor: .yellowWhite,
        earType: .prick,
        collarColorHex: "9B59B6",
        rarity: .rare,
        premiumRequired: false,
        unlockedByDefault: false,
        features: "四蹄踏雪、黃身白肚、招財吉祥",
        englishFeatures: "Snow-stepping white paws, golden coat with white belly, bringing good fortune"
    )
    
    public static let blackBackDog = Dog(
        id: "dog_black_back",
        name: "黑將軍 (黑背)",
        englishName: "General Black-Back",
        description: "背部黑亮如鞍，四肢黃褐如鐵，威風凜凜的山林守護者。",
        englishDescription: "With a glossy saddle-black back and tan paws, this handsome protector watches over the forest.",
        coatColor: .blackBack,
        earType: .prick,
        collarColorHex: "C0392B",
        rarity: .rare,
        premiumRequired: false,
        unlockedByDefault: false,
        features: "鞍狀黑背、四肢如鐵、威風凜凜",
        englishFeatures: "Saddle-black back, iron-sturdy limbs, noble and commanding presence"
    )
    
    public static let baseFreeDogs: [Dog] = [
        defaultYellowDog,
        littleBlackDog,
        littleWhiteDog,
        spottedDog,
        yellowWhiteDog,
        blackBackDog
    ]
    
    public static var freeDogs: [Dog] {
        ruralDogs
    }
    
    public static var rewardDogs: [Dog] {
        ruralDogs
    }
    
    // MARK: - 3D Miniature Collectible Dog (第 22 隻：高品質 3D 微縮收藏犬)
    public static let corgiMiniatureDog = Dog(
        id: "dog_corgi_miniature",
        name: "柯基小福",
        englishName: "Xiao Fu the Corgi",
        description: "住在兩層樓豪華微縮狗屋裡的柯基小福，短腿長身大立耳，溫暖親人，是最高品質的 3D 收藏犬。",
        englishDescription: "Xiao Fu the Corgi residing in a luxury two-story miniature dollhouse—warm, friendly, and an exquisite 3D collectible.",
        coatColor: .yellowWhite,
        earType: .prick,
        collarColorHex: "E67E22",
        rarity: .legendary,
        premiumRequired: false,
        unlockedByDefault: true,
        breed: "柯基犬",
        englishBreed: "Corgi",
        features: "短腿、長身、大立耳、溫暖親人",
        englishFeatures: "Short legs, long body, large upright ears, warm and friendly"
    )
    
    // 3D Miniature Special Collection (3D 特別展示犬清單 - 可自由擴充更多 3D 特別展示犬)
    public static let specialCollectionDogs: [Dog] = [
        corgiMiniatureDog
    ]
    
    // 105 Free/Pastoral Dogs (2D 田園犬收藏)
    public static let ruralDogs: [Dog] = generateRuralDogs()
    
    // Complete Dogs Catalog (105 隻 2D 田園犬 + 1 隻 3D 特別展示犬 = 106 隻)
    public static let allDogs: [Dog] = ruralDogs + specialCollectionDogs
    
    public static func dog(for id: String?) -> Dog {
        guard let id = id else { return littleWhiteDog }
        if let found = allDogs.first(where: { $0.id == id }) {
            return found
        }
        return littleWhiteDog
    }
    
    public static func isDogProtectedFromPenalty(dogID: String) -> Bool {
        return dogID == littleWhiteDog.id || dogID == defaultYellowDog.id || isSpecialCollection(dogID: dogID)
    }
    
    public static func isSpecialCollection(dogID: String) -> Bool {
        return specialCollectionDogs.contains { $0.id == dogID }
    }
    
    private static func generateRuralDogs() -> [Dog] {
        var dogs: [Dog] = baseFreeDogs
        
        let dogNames: [(String, String, DogCoatColor, DogEarType, DogRarity, String, String, String)] = [
            ("dog_paddy_guardian", "稻田守護犬", .yellow, .prick, .rare, "守護金黃稻穗的小管家", "Paddy Guardian", "A loyal guardian keeping watch over the golden rice paddies."),
            ("dog_mountain_scout", "山村巡山犬", .blackBack, .prick, .epic, "翻山越嶺的矯健身手", "Mountain Scout", "Agile and brave mountain explorer that patrols the forest trails."),
            ("dog_bamboo_spirit", "竹林小隱犬", .cream, .floppy, .rare, "隱居青翠竹林的靈巧小狗", "Bamboo Spirit", "A nimble companion nestled peacefully in the green bamboo grove."),
            ("dog_creek_runner", "溪畔踏水犬", .yellowWhite, .semiPrick, .rare, "最愛在清澈小溪戲水", "Creek Runner", "Loves splashing and paddling through fresh mountain streams."),
            ("dog_tea_harvester", "茶山採茶犬", .yellow, .floppy, .rare, "漫步在雲霧茶園的清香夥伴", "Tea Harvester", "A fragrant companion strolling gracefully through misty tea fields."),
            ("dog_red_flame", "赤焰赤犬", .redBrown, .prick, .epic, "毛色如秋楓赤火般耀眼", "Red Flame Dog", "Bright crimson-coated hound glowing like fiery autumn leaves."),
            ("dog_tiger_brave", "虎斑威威", .tigerStripe, .prick, .epic, "虎斑紋路霸氣威武", "Tiger Stripe Brave", "Bold and spirited pup with majestic tiger-stripe markings."),
            ("dog_silver_wolf", "銀霜灰犬", .grayWolf, .prick, .epic, "毛如寒冬白霜，機敏冷靜", "Silver Wolf", "Frost-coated and alert, calm and quick-witted in any weather."),
            ("dog_golden_luck", "金寶 (金元寶)", .yellow, .round, .legendary, "傳說中帶來豐收金穗的祥瑞靈犬", "Golden Fortune", "Legendary lucky hound that brings abundance and bountiful harvests."),
            ("dog_ink_master", "水墨太極", .spotted, .semiPrick, .legendary, "身帶水墨太極圖騰的道家神犬", "Ink Master", "Mystical spotted dog bearing fluid ink-wash harmony patterns."),
            
            // Rural Village Series (鄉村生活系列)
            ("dog_farmhouse_bao", "農家福寶", .yellowWhite, .floppy, .common, "農家院子裡最討喜的小胖墩", "Farmhouse Bao", "The friendliest, chunkiest puppy in the farm courtyard."),
            ("dog_courtyard_guard", "老宅守院犬", .black, .prick, .common, "無論颳風下雨都忠心耿耿", "Courtyard Guard", "Faithfully protects the family home through sunshine and rain."),
            ("dog_orchard_scent", "果園飄香犬", .cream, .semiPrick, .rare, "守護滿園成熟紅蘋果", "Orchard Dog", "Guards the orchard filled with sweet, ripe red apples."),
            ("dog_grain_pile", "穀堆捉迷藏", .yellow, .round, .common, "最喜歡鑽進曬穀場的草堆", "Grain Pile Dog", "Loves playing hide-and-seek in the drying grain mounds."),
            ("dog_morning_bark", "晨曦叫晨犬", .yellowWhite, .prick, .common, "天剛破曉就提醒你喝水", "Morning Bark Dog", "Greets the sunrise with happy barks to remind you to hydrate."),
            ("dog_sunset_path", "暮色歸途", .redBrown, .floppy, .rare, "夕陽下拉長身影迎主人歸來", "Sunset Path Dog", "Walks the country path under twilight, welcoming you home."),
            ("dog_firewood_cozy", "柴火烤暖犬", .blackBack, .semiPrick, .common, "冬夜圍在柴火灶旁取暖", "Firewood Dog", "Curled up comfortably near the warm hearth on winter nights."),
            ("dog_bridge_watcher", "石橋望水犬", .grayWolf, .prick, .rare, "坐在百年石拱橋上看流水", "Stone Bridge Watcher", "Enjoys sitting on the ancient stone bridge watching the river flow."),
            ("dog_lotus_sniff", "荷塘嗅荷犬", .white, .floppy, .rare, "夏日清晨在荷花池旁嗅花香", "Lotus Dog", "Takes quiet morning strolls by the blooming lotus pond."),
            ("dog_terrace_hero", "梯田小飛俠", .yellow, .prick, .rare, "層層梯田間靈活跳躍", "Terrace Hero", "Leaps effortlessly across emerald terrace steps."),
            
            // Four Seasons Series (四季節令系列)
            ("dog_spring_sprout", "春分青芽犬", .cream, .prick, .rare, "迎春花開時綻放笑臉", "Spring Sprout", "Beams with joyful smiles when spring blossoms begin to open."),
            ("dog_summer_cicada", "夏至鳴蟬犬", .yellowWhite, .floppy, .rare, "樹蔭下吐著舌頭乘涼", "Summer Cicada", "Rests in the cool shade on warm summer afternoons."),
            ("dog_autumn_grain", "秋分金穗犬", .yellow, .prick, .epic, "在熟透的麥浪中奔跑", "Autumn Grain", "Races with pure delight across fields of golden ripe grain."),
            ("dog_winter_snow", "冬至踏雪犬", .white, .semiPrick, .epic, "雪地裡留下一串串梅花腳印", "Winter Snow", "Leaves tiny blossom-shaped paw prints across fresh winter snow."),
            ("dog_rain_water", "雨水甘露犬", .yellowWhite, .floppy, .rare, "潤物無聲的春雨小精靈", "Rain Dew Dog", "A gentle spirit celebrating refreshing spring showers."),
            ("dog_grain_rain", "穀雨初晴", .cream, .prick, .rare, "採茶時節最歡樂的小跟班", "Grain Rain Dog", "A cheerful companion during the peak spring harvest."),
            ("dog_summer_breeze", "小暑荷風", .spotted, .floppy, .rare, "晚風吹過荷塘送清涼", "Summer Breeze", "Enjoys cool evening breezes drifting across the pond."),
            ("dog_autumn_dew", "白露凝晶", .grayWolf, .prick, .epic, "草葉凝露時清晨散步", "Autumn Dew", "Takes crisp morning walks as dew sparkles on blades of grass."),
            ("dog_frost_fall", "霜降楓紅", .redBrown, .prick, .epic, "滿山紅葉中的小小火苗", "Frost Fall", "A spirited blaze dancing through hillside autumn maple trees."),
            ("dog_pure_bright", "清明柳綠", .white, .round, .rare, "河畔嫩柳隨風搖曳", "Pure Bright", "Strolls gracefully along willow-lined riverbanks."),
            
            // Folk Names & Characters (鄉土百趣)
            ("dog_er_hei", "二黑子", .black, .prick, .common, "村頭李阿姨家力氣最大的黑狗", "Er Hei", "The strongest, most energetic black pup in the village."),
            ("dog_da_zhuang", "大壯", .yellow, .semiPrick, .common, "敦厚結實，最愛吃甘藷", "Da Zhuang", "Sturdy, sweet-natured pup who loves sweet potatoes."),
            ("dog_pi_dan", "皮蛋", .spotted, .floppy, .common, "鬼靈精怪，總愛藏骨頭", "Century Egg Dog", "A playful rascal always hiding his favorite chew toys."),
            ("dog_san_mao", "三毛", .yellowWhite, .round, .common, "頭頂三撮小白毛，呆萌可愛", "San Mao", "Sweet pup with three distinctive tufts of white fur."),
            ("dog_dou_dou", "豆豆", .cream, .floppy, .common, "圓滾滾小身板像顆大黃豆", "Dou Dou", "Round, adorable pup resembling a little golden bean."),
            ("dog_cui_hua", "翠花", .spotted, .floppy, .rare, "戴著紅領巾的村花狗狗", "Cui Hua", "The charming village star wearing a cute red bandana."),
            ("dog_tie_dan", "鐵蛋", .blackBack, .prick, .common, "結實耐摔，跑得比風還快", "Tie Dan", "Tough, energetic little sprinter that runs faster than the wind."),
            ("dog_huan_huan", "歡歡", .yellow, .semiPrick, .common, "見到誰都瘋狂搖尾巴", "Huan Huan", "Wags his tail enthusiastically at everyone he meets."),
            ("dog_le_le", "樂樂", .white, .floppy, .common, "整天笑瞇瞇，脾氣最好", "Le Le", "Always wearing a happy grin, the gentlest pup around."),
            ("dog_bao_zi", "肉包子", .cream, .round, .rare, "臉頰胖乎乎像熱騰騰的大肉包", "Meat Bao", "Chubby-cheeked pup as soft and warm as a steamed bun."),
            
            // Ancient & Legendary Breeds (古代名犬傳說)
            ("dog_xian_tian", "哮天后裔", .black, .prick, .legendary, "體態如豹，神威凜凜", "Celestial Hound", "A noble, panther-like hound carrying ancient celestial heritage."),
            ("dog_nine_ear", "九耳靈犬", .redBrown, .prick, .legendary, "傳說耳聽八方，預知豐年", "Nine-Eared Hound", "Legendary hound keen enough to hear all sounds and foresee good fortune."),
            ("dog_liang_zhou", "涼州玉犬", .white, .prick, .epic, "絲路傳奇名犬，溫潤如白玉", "Liangzhou Jade Dog", "A storied Silk Road companion, smooth and gentle as white jade."),
            ("dog_bashan_hound", "巴山獵犬", .tigerStripe, .prick, .epic, "巴蜀崇山峻嶺間的矯捷獵手", "Bashan Hound", "An agile hunter born among the misty highland ranges."),
            ("dog_guangxi_hound", "廣西土獵", .yellow, .prick, .epic, "耐力驚人，速度如電", "Guangxi Hunter", "Renowned for remarkable endurance and lightning-fast agility."),
            ("dog_shaanxi_fine", "細犬追風", .cream, .floppy, .epic, "線條極致流暢的古代疾速細犬", "Breeze Chaser", "Graceful ancient coursing hound with unmatched sleek speed."),
            ("dog_shandong_fine", "山東細犬", .yellowWhite, .floppy, .epic, "名畫《十駿犬》中的同款名犬", "Shandong Xi Dog", "An iconic heritage courser featured in classic masterpiece paintings."),
            ("dog_hunan_wolf", "湖南狼青", .grayWolf, .prick, .epic, "眼神如炬，威風赫赫", "Hunan Wolf-Coat", "Commanding presence with piercing eyes and courageous spirit."),
            ("dog_tengchong_snow", "騰衝雪犬", .white, .prick, .epic, "滇西雪山守護者", "Tengchong Snow Dog", "Noble protector of the high snowcapped mountain ranges."),
            ("dog_guizhou_flower", "下司花犬", .spotted, .prick, .legendary, "雲貴高原珍寶，忠勇雙全", "Xiasi Flower Hound", "Treasured highland hunting hound celebrated for loyalty and courage.")
        ]
        
        for item in dogNames {
            let feat = featuresForDog(id: item.0)
            let dog = Dog(
                id: item.0,
                name: item.1,
                englishName: item.6,
                description: item.5,
                englishDescription: item.7,
                coatColor: item.2,
                earType: item.3,
                collarColorHex: item.4 == .legendary ? "F1C40F" : (item.4 == .epic ? "9B59B6" : "E67E22"),
                rarity: item.4,
                premiumRequired: false,
                unlockedByDefault: false,
                breed: "田園犬",
                englishBreed: "Pastoral Dog",
                features: feat.features,
                englishFeatures: feat.englishFeatures
            )
            dogs.append(dog)
        }
        
        // Generate up to 105 distinct Chinese rural dogs for full rural dog architecture
        let prefixes = ["小", "阿", "大", "老", "金", "玉", "飛", "青", "雲", "鄉", "春", "夏", "秋", "冬", "山", "水", "田", "野", "福", "祿"]
        let suffixes = ["汪", "財", "福", "寶", "順", "喜", "勇", "健", "歡", "慶", "瑞", "安", "平", "泰", "富", "貴", "龍", "虎", "豹", "星"]
        let englishPrefixes = ["Lucky", "Buddy", "Rusty", "Rocky", "Sunny", "Cookie", "Milo", "Toby", "Buster", "Bruno", "Coco", "Sparky", "Archie", "Teddy", "Finn", "Leo", "Ollie", "Jasper", "Dexter", "Benny"]
        let englishSuffixes = ["Bao", "Wang", "Joy", "Star", "Fawn", "Dash", "Scout", "Hero", "Ranger", "Rover", "Pip", "Beau", "Champ", "Duke", "Bear", "Shadow", "Sammy", "Patch", "Chief", "Ziggy"]
        
        var counter = 1
        while dogs.count < 105 {
            let pIndex = counter % prefixes.count
            let sIndex = (counter * 3) % suffixes.count
            let coat = DogCoatColor.allCases[counter % DogCoatColor.allCases.count]
            let ear = DogEarType.allCases[counter % DogEarType.allCases.count]
            let rarity: DogRarity = counter % 10 == 0 ? .legendary : (counter % 4 == 0 ? .epic : (counter % 2 == 0 ? .rare : .common))
            let name = "\(prefixes[pIndex])\(suffixes[sIndex])"
            let enName = "\(englishPrefixes[pIndex]) \(englishSuffixes[sIndex])"
            let id = "dog_rural_\(counter)"
            let feat = featuresForDog(id: id)
            
            let dog = Dog(
                id: id,
                name: "\(name) (\(coat.chineseTitle))",
                englishName: "\(enName) (\(coat.englishTitle))",
                description: "來自鄉間田野的可愛夥伴，每天期待與你一起喝水打卡！",
                englishDescription: "A lovely companion from the countryside fields, looking forward to drinking water with you every day!",
                coatColor: coat,
                earType: ear,
                collarColorHex: "3498DB",
                rarity: rarity,
                premiumRequired: false,
                unlockedByDefault: false,
                breed: "田園犬",
                englishBreed: "Pastoral Dog",
                features: feat.features,
                englishFeatures: feat.englishFeatures
            )
            dogs.append(dog)
            counter += 1
        }
        
        return dogs
    }
    
    public static func featuresForDog(id: String) -> (features: String, englishFeatures: String) {
        switch id {
        case "dog_yellow":
            return ("忠誠溫順、熱情搖尾、守護院門", "Loyal and gentle, enthusiastic tail-wagger, faithful gate guardian")
        case "dog_black":
            return ("眼神機靈、步伐矯健、忠心可靠", "Alert eyes, agile steps, and loyal companionship")
        case "dog_white":
            return ("雪白如雲、安靜黏人、暖心陪伴", "Snowy white coat, quiet and affectionate, heartwarming companion")
        case "dog_spotted":
            return ("黑白花斑、活潑好奇、喜追彩蝶", "Spotted black and white, playful and curious, loves chasing butterflies")
        case "dog_yellow_white":
            return ("四蹄踏雪、黃身白肚、招財吉祥", "Snow-stepping white paws, golden coat with white belly, bringing good fortune")
        case "dog_black_back":
            return ("鞍狀黑背、四肢如鐵、威風凜凜", "Saddle-black back, iron-sturdy limbs, noble and commanding presence")
        case "dog_paddy_guardian":
            return ("守望金穗、驅趕麻雀、勤勞忠懇", "Watching over golden grain, diligent field protector, tireless helper")
        case "dog_creek_runner":
            return ("喜愛戲水、踏水輕盈、清涼活潑", "Loves splashing in streams, nimble and light-footed, refreshingly spirited")
        case "dog_farmhouse_bao":
            return ("體型圓滾、親人討喜、憨厚可愛", "Chubby and cuddly, friendly to all, endearing and good-natured")
        case "dog_courtyard_guard":
            return ("風雨無阻、守護家門、沉穩忠誠", "Guards the home rain or shine, calm temperament, unwavering fidelity")
        case "dog_grain_pile":
            return ("愛鑽草堆、捉迷藏高手、頑皮靈巧", "Loves diving into haystack piles, hide-and-seek master, playful and clever")
        case "dog_morning_bark":
            return ("破曉啼聲、準時催醒、活力充沛", "Greets the dawn promptly, energetic morning bark, full of vitality")
        case "dog_er_hei":
            return ("力大無窮、奔跑如飛、淳樸熱情", "Endlessly strong, swift as wind, honest and enthusiastic spirit")
        case "dog_da_zhuang":
            return ("骨骼粗壯、敦厚結實、熱愛地瓜", "Sturdy bone structure, robust and reliable, sweet potato enthusiast")
        case "dog_pi_dan":
            return ("鬼靈精怪、愛藏骨頭、眼珠靈動", "Mischievous and clever, hoards favorite toys, bright inquisitive eyes")
        case "dog_san_mao":
            return ("頭頂三撮白毛、呆萌純真、惹人憐愛", "Three white tufts on head, adorably innocent, irresistibly charming")
        case "dog_dou_dou":
            return ("身如黃豆、步態搖擺、親切黏人", "Round like a little bean, cheerful waddling gait, sweet and snuggly")
        case "dog_tie_dan":
            return ("結實耐摔、速度飛快、勇敢無畏", "Tough and resilient, lightning speed, fearless rural explorer")
        case "dog_huan_huan":
            return ("尾巴搖個不停、見人就笑、樂觀陽光", "Nonstop tail wagging, greets everyone with smiles, sunny and cheerful")
        case "dog_le_le":
            return ("眉開眼笑、溫和沉著、脾氣最好", "Always wearing a happy expression, gentle and patient, sweetest temperament")
        case "dog_bao_zi":
            return ("雙頰圓潤飽滿、手感軟萌、溫暖療癒", "Plump chubby cheeks, wonderfully soft to pet, warm and comforting")
        case "dog_corgi_miniature":
            return ("短腿、長身、大立耳、溫暖親人", "Short legs, long body, large upright ears, warm and friendly")
        default:
            return ("活潑忠誠、天性樂觀、陪伴左右", "Playful and loyal, cheerful nature, always by your side")
        }
    }
}

