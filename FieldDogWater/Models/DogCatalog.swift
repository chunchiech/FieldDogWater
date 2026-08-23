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
        description: "經典的中華田園黃狗，忠誠溫順，總是守在院子門口搖著尾巴歡迎你喝水。",
        coatColor: .yellow,
        earType: .prick,
        collarColorHex: "E74C3C",
        rarity: .common,
        premiumRequired: false,
        unlockedByDefault: true
    )
    
    public static let littleBlackDog = Dog(
        id: "dog_black",
        name: "小黑 (黑旋風)",
        englishName: "Little Black",
        description: "全身烏黑亮麗，眼神機靈，步伐矯健，是看家護院與田野巡邏的第一好手。",
        coatColor: .black,
        earType: .semiPrick,
        collarColorHex: "3498DB",
        rarity: .common,
        premiumRequired: false,
        unlockedByDefault: true
    )
    
    public static let littleWhiteDog = Dog(
        id: "dog_white",
        name: "小白 (雲朵)",
        englishName: "Little White",
        description: "毛色如冬日初雪般純淨，性格安靜黏人，喜歡趴在田埂邊曬太陽看你補水。",
        coatColor: .white,
        earType: .floppy,
        collarColorHex: "2ECC71",
        rarity: .common,
        premiumRequired: false,
        unlockedByDefault: true
    )
    
    public static let spottedDog = Dog(
        id: "dog_spotted",
        name: "花花 (斑斑)",
        englishName: "Hua Hua (Spotted)",
        description: "黑白相間的可愛花斑犬，充滿好奇心，最喜歡在稻田旁抓蝴蝶。",
        coatColor: .spotted,
        earType: .prick,
        collarColorHex: "F39C12",
        rarity: .common,
        premiumRequired: false,
        unlockedByDefault: true
    )
    
    public static let yellowWhiteDog = Dog(
        id: "dog_yellow_white",
        name: "阿黃 (四蹄踏雪)",
        englishName: "Ah Huang",
        description: "黃身白肚白腳踝，古人稱『四蹄踏雪』，帶來吉祥與好運的好夥伴。",
        coatColor: .yellowWhite,
        earType: .prick,
        collarColorHex: "9B59B6",
        rarity: .rare,
        premiumRequired: false,
        unlockedByDefault: true
    )
    
    public static let blackBackDog = Dog(
        id: "dog_black_back",
        name: "黑將軍 (黑背)",
        englishName: "General Black-Back",
        description: "背部黑亮如鞍，四肢黃褐如鐵，威風凜凜的山林守護者。",
        coatColor: .blackBack,
        earType: .prick,
        collarColorHex: "C0392B",
        rarity: .rare,
        premiumRequired: false,
        unlockedByDefault: true
    )
    
    // Exclusive Premium Dog Skin
    public static let premiumOrangeChibiDog = Dog(
        id: "dog_orange_chibi",
        name: "橘寶 (Q版田園犬)",
        englishName: "Orange Chibi Dog (PRO)",
        description: "特別限定版 3D Q版萌系橘色田園犬，配戴幸運小花綠領巾，專屬於 PRO 會員的超萌陪伴小主角！",
        coatColor: .yellow,
        earType: .prick,
        collarColorHex: "2ECC71",
        rarity: .legendary,
        premiumRequired: true,
        unlockedByDefault: false
    )
    
    public static let freeDogs: [Dog] = [
        defaultYellowDog,
        littleBlackDog,
        littleWhiteDog,
        spottedDog,
        yellowWhiteDog,
        blackBackDog
    ]
    
    // Complete 100+ Dogs Catalog
    public static let allDogs: [Dog] = generate100Dogs()
    
    public static func dog(for id: String?) -> Dog {
        guard let id = id else { return defaultYellowDog }
        if let found = allDogs.first(where: { $0.id == id }) {
            return found
        }
        return defaultYellowDog
    }
    
    private static func generate100Dogs() -> [Dog] {
        var dogs: [Dog] = [premiumOrangeChibiDog] + freeDogs
        
        let dogNames: [(String, String, DogCoatColor, DogEarType, DogRarity, String, String)] = [
            ("dog_paddy_guardian", "稻田守護犬", .yellow, .prick, .rare, "守護金黃稻穗的小管家", "Paddy Guardian"),
            ("dog_mountain_scout", "山村巡山犬", .blackBack, .prick, .epic, "翻山越嶺的矯健身手", "Mountain Scout"),
            ("dog_bamboo_spirit", "竹林小隱犬", .cream, .floppy, .rare, "隱居青翠竹林的靈巧小狗", "Bamboo Spirit"),
            ("dog_creek_runner", "溪畔踏水犬", .yellowWhite, .semiPrick, .rare, "最愛在清澈小溪戲水", "Creek Runner"),
            ("dog_tea_harvester", "茶山採茶犬", .yellow, .floppy, .rare, "漫步在雲霧茶園的清香夥伴", "Tea Harvester"),
            ("dog_red_flame", "赤焰赤犬", .redBrown, .prick, .epic, "毛色如秋楓赤火般耀眼", "Red Flame Dog"),
            ("dog_tiger_brave", "虎斑威威", .tigerStripe, .prick, .epic, "虎斑紋路霸氣威武", "Tiger Stripe Brave"),
            ("dog_silver_wolf", "銀霜灰犬", .grayWolf, .prick, .epic, "毛如寒冬白霜，機敏冷靜", "Silver Wolf"),
            ("dog_golden_luck", "金寶 (金元寶)", .yellow, .round, .legendary, "傳說中帶來豐收金穗的祥瑞靈犬", "Golden Fortune"),
            ("dog_ink_master", "水墨太極", .spotted, .semiPrick, .legendary, "身帶水墨太極圖騰的道家神犬", "Ink Master"),
            
            // Rural Village Series (鄉村生活系列)
            ("dog_farmhouse_bao", "農家福寶", .yellowWhite, .floppy, .common, "農家院子裡最討喜的小胖墩", "Farmhouse Bao"),
            ("dog_courtyard_guard", "老宅守院犬", .black, .prick, .common, "無論颳風下雨都忠心耿耿", "Courtyard Guard"),
            ("dog_orchard_scent", "果園飄香犬", .cream, .semiPrick, .rare, "守護滿園成熟紅蘋果", "Orchard Dog"),
            ("dog_grain_pile", "穀堆捉迷藏", .yellow, .round, .common, "最喜歡鑽進曬穀場的草堆", "Grain Pile Dog"),
            ("dog_morning_bark", "晨曦叫晨犬", .yellowWhite, .prick, .common, "天剛破曉就提醒你喝水", "Morning Bark Dog"),
            ("dog_sunset_path", "暮色歸途", .redBrown, .floppy, .rare, "夕陽下拉長身影迎主人歸來", "Sunset Path Dog"),
            ("dog_firewood_cozy", "柴火烤暖犬", .blackBack, .semiPrick, .common, "冬夜圍在柴火灶旁取暖", "Firewood Dog"),
            ("dog_bridge_watcher", "石橋望水犬", .grayWolf, .prick, .rare, "坐在百年石拱橋上看流水", "Stone Bridge Watcher"),
            ("dog_lotus_sniff", "荷塘嗅荷犬", .white, .floppy, .rare, "夏日清晨在荷花池旁嗅花香", "Lotus Dog"),
            ("dog_terrace_hero", "梯田小飛俠", .yellow, .prick, .rare, "層層梯田間靈活跳躍", "Terrace Hero"),
            
            // Four Seasons Series (四季節令系列)
            ("dog_spring_sprout", "春分青芽犬", .cream, .prick, .rare, "迎春花開時綻放笑臉", "Spring Sprout"),
            ("dog_summer_cicada", "夏至鳴蟬犬", .yellowWhite, .floppy, .rare, "樹蔭下吐著舌頭乘涼", "Summer Cicada"),
            ("dog_autumn_grain", "秋分金穗犬", .yellow, .prick, .epic, "在熟透的麥浪中奔跑", "Autumn Grain"),
            ("dog_winter_snow", "冬至踏雪犬", .white, .semiPrick, .epic, "雪地裡留下一串串梅花腳印", "Winter Snow"),
            ("dog_rain_water", "雨水甘露犬", .yellowWhite, .floppy, .rare, "潤物無聲的春雨小精靈", "Rain Dew Dog"),
            ("dog_grain_rain", "穀雨初晴", .cream, .prick, .rare, "採茶時節最歡樂的小跟班", "Grain Rain Dog"),
            ("dog_summer_breeze", "小暑荷風", .spotted, .floppy, .rare, "晚風吹過荷塘送清涼", "Summer Breeze"),
            ("dog_autumn_dew", "白露凝晶", .grayWolf, .prick, .epic, "草葉凝露時清晨散步", "Autumn Dew"),
            ("dog_frost_fall", "霜降楓紅", .redBrown, .prick, .epic, "滿山紅葉中的小小火苗", "Frost Fall"),
            ("dog_pure_bright", "清明柳綠", .white, .round, .rare, "河畔嫩柳隨風搖曳", "Pure Bright"),
            
            // Folk Names & Characters (鄉土百趣)
            ("dog_er_hei", "二黑子", .black, .prick, .common, "村頭李阿姨家力氣最大的黑狗", "Er Hei"),
            ("dog_da_zhuang", "大壯", .yellow, .semiPrick, .common, "敦厚結實，最愛吃甘藷", "Da Zhuang"),
            ("dog_pi_dan", "皮蛋", .spotted, .floppy, .common, "鬼靈精怪，總愛藏骨頭", "Century Egg Dog"),
            ("dog_san_mao", "三毛", .yellowWhite, .round, .common, "頭頂三撮小白毛，呆萌可愛", "San Mao"),
            ("dog_dou_dou", "豆豆", .cream, .floppy, .common, "圓滾滾小身板像顆大黃豆", "Dou Dou"),
            ("dog_cui_hua", "翠花", .spotted, .floppy, .rare, "戴著紅領巾的村花狗狗", "Cui Hua"),
            ("dog_tie_dan", "鐵蛋", .blackBack, .prick, .common, "結實耐摔，跑得比風還快", "Tie Dan"),
            ("dog_huan_huan", "歡歡", .yellow, .semiPrick, .common, "見到誰都瘋狂搖尾巴", "Huan Huan"),
            ("dog_le_le", "樂樂", .white, .floppy, .common, "整天笑瞇瞇，脾氣最好", "Le Le"),
            ("dog_bao_zi", "肉包子", .cream, .round, .rare, "臉頰胖乎乎像熱騰騰的大肉包", "Meat Bao"),
            
            // Ancient & Legendary Breeds (古代名犬傳說)
            ("dog_xian_tian", "哮天后裔", .black, .prick, .legendary, "體態如豹，神威凜凜", "Celestial Hound"),
            ("dog_nine_ear", "九耳靈犬", .redBrown, .prick, .legendary, "傳說耳聽八方，預知豐年", "Nine-Eared Hound"),
            ("dog_liang_zhou", "涼州玉犬", .white, .prick, .epic, "絲路傳奇名犬，溫潤如白玉", "Liangzhou Jade Dog"),
            ("dog_bashan_hound", "巴山獵犬", .tigerStripe, .prick, .epic, "巴蜀崇山峻嶺間的矯捷獵手", "Bashan Hound"),
            ("dog_guangxi_hound", "廣西土獵", .yellow, .prick, .epic, "耐力驚人，速度如電", "Guangxi Hunter"),
            ("dog_shaanxi_fine", "細犬追風", .cream, .floppy, .epic, "線條極致流暢的古代疾速細犬", "Breeze Chaser"),
            ("dog_shandong_fine", "山東細犬", .yellowWhite, .floppy, .epic, "名畫《十駿犬》中的同款名犬", "Shandong Xi Dog"),
            ("dog_hunan_wolf", "湖南狼青", .grayWolf, .prick, .epic, "眼神如炬，威風赫赫", "Hunan Wolf-Coat"),
            ("dog_tengchong_snow", "騰衝雪犬", .white, .prick, .epic, "滇西雪山守護者", "Tengchong Snow Dog"),
            ("dog_guizhou_flower", "下司花犬", .spotted, .prick, .legendary, "雲貴高原珍寶，忠勇雙全", "Xiasi Flower Hound")
        ]
        
        for item in dogNames {
            let dog = Dog(
                id: item.0,
                name: item.1,
                englishName: item.6,
                description: item.5,
                coatColor: item.2,
                earType: item.3,
                collarColorHex: item.4 == .legendary ? "F1C40F" : (item.4 == .epic ? "9B59B6" : "E67E22"),
                rarity: item.4,
                premiumRequired: true,
                unlockedByDefault: false
            )
            dogs.append(dog)
        }
        
        // Generate up to 105 distinct Chinese rural dogs for full 100+ architecture
        let prefixes = ["小", "阿", "大", "老", "金", "玉", "飛", "青", "雲", "鄉", "春", "夏", "秋", "冬", "山", "水", "田", "野", "福", "祿"]
        let suffixes = ["汪", "財", "福", "寶", "順", "喜", "勇", "健", "歡", "慶", "瑞", "安", "平", "泰", "富", "貴", "龍", "虎", "豹", "星"]
        
        var counter = 1
        while dogs.count < 105 {
            let pIndex = counter % prefixes.count
            let sIndex = (counter * 3) % suffixes.count
            let coat = DogCoatColor.allCases[counter % DogCoatColor.allCases.count]
            let ear = DogEarType.allCases[counter % DogEarType.allCases.count]
            let rarity: DogRarity = counter % 10 == 0 ? .legendary : (counter % 4 == 0 ? .epic : (counter % 2 == 0 ? .rare : .common))
            let name = "\(prefixes[pIndex])\(suffixes[sIndex])"
            let id = "dog_rural_\(counter)"
            
            let dog = Dog(
                id: id,
                name: "\(name) (\(coat.rawValue))",
                englishName: "\(name) Dog",
                description: "來自鄉間田野的可愛夥伴，每天期待與你一起喝水打卡！",
                coatColor: coat,
                earType: ear,
                collarColorHex: "3498DB",
                rarity: rarity,
                premiumRequired: true,
                unlockedByDefault: false
            )
            dogs.append(dog)
            counter += 1
        }
        
        return dogs
    }
}
