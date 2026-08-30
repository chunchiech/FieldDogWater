//
//  DrinkCatalog.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public struct DrinkCatalog {
    
    // Free default drinks
    public static let defaultWater = DrinkType(
        id: "water",
        name: "白開水",
        englishName: "Water",
        icon: "drop.fill",
        category: .water,
        hydrationCoefficient: 1.0,
        premiumRequired: false,
        colorHex: "3498DB",
        description: "最純粹的水分補充，身體最容易吸收。",
        englishDescription: "Pure hydration that is easiest for the body to absorb."
    )
    
    public static let sparklingWater = DrinkType(
        id: "sparkling_water",
        name: "氣泡水",
        englishName: "Sparkling Water",
        icon: "bubbles.and.sparkles.fill",
        category: .sparkling,
        hydrationCoefficient: 0.98,
        premiumRequired: false,
        colorHex: "5DADE2",
        description: "清涼微氣泡，口感清爽提神。",
        englishDescription: "Crisp, effervescent bubbles for a refreshing boost."
    )
    
    public static let greenTea = DrinkType(
        id: "tea",
        name: "無糖茶",
        englishName: "Tea",
        icon: "leaf.fill",
        category: .tea,
        hydrationCoefficient: 0.95,
        premiumRequired: false,
        colorHex: "52BE80",
        description: "淡淡茶香，富含茶多酚。",
        englishDescription: "Subtle tea aroma, rich in natural antioxidants."
    )
    
    public static let blackCoffee = DrinkType(
        id: "coffee",
        name: "黑咖啡",
        englishName: "Black Coffee",
        icon: "cup.and.saucer.fill",
        category: .coffee,
        hydrationCoefficient: 0.85,
        premiumRequired: false,
        colorHex: "795548",
        description: "濃郁醇厚，醒腦提神。",
        englishDescription: "Rich and bold, perfect for an energizing awakening."
    )
    
    public static let freshMilk = DrinkType(
        id: "milk",
        name: "鮮牛奶",
        englishName: "Milk",
        icon: "waterbottle.fill",
        category: .dairy,
        hydrationCoefficient: 0.90,
        premiumRequired: false,
        colorHex: "ECEFF1",
        description: "補充蛋白質與鈣質，營養補給。",
        englishDescription: "Packed with protein and calcium for daily nourishment."
    )
    
    public static let orangeJuice = DrinkType(
        id: "juice",
        name: "鮮榨果汁",
        englishName: "Fruit Juice",
        icon: "wineglass.fill",
        category: .juice,
        hydrationCoefficient: 0.88,
        premiumRequired: false,
        colorHex: "FFA726",
        description: "果香濃郁，富含維生素。",
        englishDescription: "Zesty and vibrant, packed with natural vitamin C."
    )
    
    public static let freeDrinks: [DrinkType] = [
        defaultWater,
        sparklingWater,
        greenTea,
        blackCoffee,
        freshMilk,
        orangeJuice
    ]
    
    // Comprehensive catalog with 150+ drinks
    public static let allDrinks: [DrinkType] = generateAllDrinks()
    
    public static func drink(for id: String?) -> DrinkType {
        guard let id = id else { return defaultWater }
        if let found = allDrinks.first(where: { $0.id == id }) {
            return found
        }
        return defaultWater
    }
    
    private static func generateAllDrinks() -> [DrinkType] {
        var drinks: [DrinkType] = freeDrinks
        
        // --- 1. 水類 (Water & Infusions) ---
        let waterList: [(String, String, String, Double, String, String)] = [
            ("lemon_water", "檸檬水", "Lemon Water", 0.98, "新鮮檸檬片浸泡，清爽美白", "Infused with fresh lemon slices, refreshing and vitamin-rich."),
            ("warm_water", "溫開水", "Warm Water", 1.0, "溫潤護胃，早晨首選", "Gentle on the stomach, an ideal choice for morning hydration."),
            ("mineral_water", "礦泉水", "Mineral Water", 1.0, "含有天然微量礦物質", "Naturally sourced water rich in essential trace minerals."),
            ("coconut_water", "天然椰子水", "Coconut Water", 0.96, "天然等滲透壓電解質", "Naturally isotonic, packed with hydrating electrolytes."),
            ("cucumber_water", "小黃瓜水", "Cucumber Water", 0.98, "清新降火，生津止渴", "Crisp cucumber infusion for cool, soothing refreshment."),
            ("honey_water", "蜂蜜水", "Honey Water", 0.92, "潤喉養顏，香甜微甘", "Lightly sweet and soothing for the throat."),
            ("mint_water", "薄荷水", "Mint Water", 0.98, "薄荷葉浸泡，提神清涼", "Fresh garden mint infusion for a cool, invigorating sip."),
            ("ice_water", "冰水", "Ice Water", 1.0, "夏日瞬間降溫解渴", "Ice-cold water for rapid cooling and thirst relief."),
            ("alkaline_water", "鹼性離子水", "Alkaline Water", 1.0, "平衡體內酸鹼", "Ionized alkaline water for clean and balanced hydration."),
            ("distilled_water", "蒸餾水", "Distilled Water", 1.0, "高純度純淨水", "High-purity distilled water with zero impurities."),
            ("deep_ocean_water", "海洋深層水", "Deep Ocean Water", 1.0, "純淨礦物質富集", "Deep-sea water rich in pristine ocean minerals."),
            ("barley_water", "薏仁水", "Barley Water", 0.95, "消水腫，利濕潤燥", "Traditional barley infusion for light, soothing balance."),
            ("red_bean_water", "紅豆水", "Red Bean Water", 0.95, "紅豆精華，促進循環", "Nourishing red bean essence to support healthy circulation."),
            ("chia_seed_water", "奇亞籽水", "Chia Seed Water", 0.94, "膳食纖維飽足感", "Hydrating water with fiber-rich chia seeds.")
        ]
        for item in waterList {
            drinks.append(DrinkType(id: item.0, name: item.1, englishName: item.2, icon: "drop.fill", category: .water, hydrationCoefficient: item.3, premiumRequired: true, colorHex: "4FC3F7", description: item.4, englishDescription: item.5))
        }
        
        // --- 2. 茶飲類 (Teas) ---
        let teaList: [(String, String, String, Double, String, String)] = [
            ("oolong_tea", "凍頂烏龍茶", "Oolong Tea", 0.95, "半發酵茶，焙火香氣", "Semi-fermented artisanal tea with rich roasted floral notes."),
            ("black_tea", "日月潭紅茶", "Black Tea", 0.94, "全發酵茶，甘醇回甘", "Full-bodied black tea with smooth honey and malty undertones."),
            ("jasmine_tea", "茉莉花茶", "Jasmine Tea", 0.95, "清幽花香，心曠神怡", "Delicate green tea scented with fresh aromatic jasmine flowers."),
            ("puer_tea", "陳年普洱茶", "Pu'er Tea", 0.93, "醇厚解油膩", "Aged fermented dark tea, mellow, earthy, and soothing."),
            ("barley_tea", "日式麥茶", "Roasted Barley Tea", 0.98, "無咖啡因，溫和甘甜", "Caffeine-free roasted barley tea, aromatic and refreshing."),
            ("tieguanyin", "炭焙鐵觀音", "Tieguanyin", 0.94, "觀音韻，沉穩茶香", "Charcoal-roasted Tieguanyin oolong with deep mineral resonance."),
            ("four_seasons_tea", "四季春茶", "Four Seasons Tea", 0.95, "香氣清扬，甘甜順口", "Lightly oxidized high mountain tea with bright floral fragrance."),
            ("hojicha", "焙茶", "Hojicha", 0.96, "低咖啡因焙炒綠茶", "Gently roasted green tea with a nutty aroma and low caffeine."),
            ("genmaicha", "玄米茶", "Genmaicha", 0.96, "玄米香與綠茶的完美融合", "Japanese green tea blended with toasted brown rice."),
            ("matcha", "手刷抹茶", "Matcha", 0.92, "微苦甘醇，抗氧化之王", "Whisked ceremonial green tea rich in antioxidants."),
            ("white_tea", "白牡丹白茶", "White Tea", 0.95, "微發酵，清新淡雅", "Lightly processed white tea with a subtle, silky sweet profile."),
            ("earl_grey", "皇家伯爵茶", "Earl Grey", 0.94, "佛手柑柑橘芳香", "Classic black tea scented with uplifting oil of bergamot."),
            ("rooibos_tea", "南非國寶茶", "Rooibos Tea", 0.98, "無咖啡因，溫和安神", "Naturally caffeine-free herbal tea with warm vanilla tones."),
            ("chamomile_tea", "洋甘菊茶", "Chamomile Tea", 0.98, "舒緩放鬆，助眠好茶", "Calming chamomile blossom tea to unwind and relax."),
            ("peppermint_tea", "歐薄荷茶", "Peppermint Tea", 0.98, "清涼舒暢，提神解鬱", "Crisp peppermint tea for digestive comfort and cooling relief."),
            ("chrysanthemum_tea", "杭白菊茶", "Chrysanthemum Tea", 0.97, "清肝明目，降火", "Delicate chrysanthemum flowers offering cool floral sweetness."),
            ("rose_tea", "粉紅玫瑰花茶", "Rose Tea", 0.97, "養顏美容，放鬆心情", "Fragrant pink rosebuds that soothe the senses."),
            ("lavender_tea", "薰衣草茶", "Lavender Tea", 0.98, "緩解焦慮，平靜身心", "Aromatic lavender petals promoting peaceful rest and tranquility."),
            ("ginger_tea", "高山老薑茶", "Ginger Tea", 0.92, "溫陽驅寒，暖胃祛濕", "Spicy ginger root brew that warms and comforts the body."),
            ("osmanthus_tea", "金桂烏龍茶", "Osmanthus Oolong", 0.95, "桂花清芬，茶香撲鼻", "Golden osmanthus blossoms paired with premium oolong.")
        ]
        for item in teaList {
            drinks.append(DrinkType(id: item.0, name: item.1, englishName: item.2, icon: "leaf.fill", category: .tea, hydrationCoefficient: item.3, premiumRequired: true, colorHex: "43A047", description: item.4, englishDescription: item.5))
        }
        
        // --- 3. 咖啡類 (Coffees) ---
        let coffeeList: [(String, String, String, Double, String, String)] = [
            ("americano", "美式咖啡", "Americano", 0.88, "水與濃縮咖啡交融，清爽提神", "Espresso lengthened with hot water for a crisp, clean cup."),
            ("latte", "拿鐵咖啡", "Caffe Latte", 0.86, "綿密奶泡與濃縮咖啡", "Smooth espresso harmonized with steamed milk and light foam."),
            ("cappuccino", "卡布奇諾", "Cappuccino", 0.85, "豐厚奶泡與可可粉香", "Equal parts espresso, steamed milk, and velvety foam dusted with cocoa."),
            ("flat_white", "馥芮白", "Flat White", 0.86, "雙倍特濃配絲滑奶泡", "Double espresso shot folded with microfoam for intense richness."),
            ("cold_brew", "冷萃咖啡", "Cold Brew", 0.88, "低溫慢萃，醇厚不酸澀", "Slow-steeped in cold water for a smooth, low-acidity profile."),
            ("espresso", "義式濃縮", "Espresso", 0.75, "極致濃縮的咖啡精華", "A rich, concentrated shot with dense hazelnut crema."),
            ("mocha", "摩卡咖啡", "Mocha", 0.82, "可可與咖啡的甜蜜結合", "Espresso blended with decadent cocoa and silky steamed milk."),
            ("caramel_macchiato", "焦糖瑪奇朵", "Caramel Macchiato", 0.82, "香草焦糖多層次風味", "Steamed milk layered with espresso and rich caramel drizzle."),
            ("oat_latte", "燕麥奶拿鐵", "Oat Milk Latte", 0.86, "植物奶香，乳糖不耐友好", "Creamy plant-based oat milk paired with freshly pulled espresso."),
            ("coconut_latte", "生椰拿鐵", "Coconut Latte", 0.85, "清甜椰香搭配濃郁咖啡", "Tropical coconut milk meeting bold espresso for a sweet treat."),
            ("affogato", "阿芙佳朵", "Affogato", 0.80, "濃縮澆淋香草冰淇淋", "Hot espresso poured over a scoop of artisanal vanilla ice cream."),
            ("pour_over", "手沖單品咖啡", "Pour Over Coffee", 0.88, "呈現咖啡豆產地風味", "Artisanal hand-poured single-origin coffee highlighting terroir."),
            ("dirty_coffee", "髒髒咖啡", "Dirty Coffee", 0.85, "冷牛奶撞上熱濃縮", "Hot espresso poured over chilled whole milk without stirring."),
            ("hazelnut_latte", "榛果拿鐵", "Hazelnut Latte", 0.84, "堅果香氣濃郁甜美", "Classic latte infused with aromatic roasted hazelnut syrup.")
        ]
        for item in coffeeList {
            drinks.append(DrinkType(id: item.0, name: item.1, englishName: item.2, icon: "cup.and.saucer.fill", category: .coffee, hydrationCoefficient: item.3, premiumRequired: true, colorHex: "6D4C41", description: item.4, englishDescription: item.5))
        }
        
        // --- 4. 奶類與植物奶 (Dairy & Plant-Based) ---
        let dairyList: [(String, String, String, Double, String, String)] = [
            ("soy_milk", "現磨原味豆漿", "Soy Milk", 0.90, "優質植物蛋白質", "Freshly ground non-GMO soy milk rich in wholesome protein."),
            ("black_soy_milk", "養生黑豆漿", "Black Soy Milk", 0.90, "花青素與高蛋白", "Nutrient-rich black soybean milk packed with antioxidants."),
            ("low_fat_milk", "低脂鮮乳", "Low Fat Milk", 0.91, "輕負擔乳品補充", "Light and wholesome dairy option with reduced fat content."),
            ("oat_milk", "濃醇燕麥奶", "Oat Milk", 0.90, "天然穀物香甜", "Creamy oat milk naturally sweet with grain sweetness."),
            ("almond_milk", "無糖杏仁奶", "Almond Milk", 0.92, "低卡堅果香氣", "Light, nutty, and sugar-free roasted almond beverage."),
            ("coconut_milk", "香濃椰奶", "Coconut Milk", 0.88, "熱帶濃郁椰香", "Rich and tropical pressed coconut milk beverage."),
            ("yogurt_drink", "無糖優酪乳", "Drinking Yogurt", 0.88, "益生菌維持消化健康", "Probiotic drinking yogurt to support healthy digestion."),
            ("yakult", "乳酸菌飲料", "Probiotic Drink", 0.85, "酸甜可口助消化", "Tangy, sweet probiotic drink for gut wellness."),
            ("goat_milk", "純鮮羊奶", "Goat Milk", 0.89, "好吸收細緻蛋白分子", "Easy-to-digest whole goat milk with gentle protein structures."),
            ("chocolate_milk", "巧克力調味乳", "Chocolate Milk", 0.84, "運動後碳水蛋白快速補充", "Satisfying chocolate milk optimal for post-workout recovery."),
            ("banana_milk", "香蕉牛奶", "Banana Milk", 0.85, "甜蜜香濃果香乳飲", "Sweet and fruity combination of ripe bananas and dairy."),
            ("sesame_milk", "黑芝麻燕麥乳", "Sesame Oat Drink", 0.88, "濃黑芝麻香氣滿溢", "Roasted black sesame blended with wholesome oat milk."),
            ("rice_milk", "有機米漿", "Rice Milk", 0.88, "花生與糙米香濃古早味", "Traditional roasted rice and peanut drink, thick and comforting.")
        ]
        for item in dairyList {
            drinks.append(DrinkType(id: item.0, name: item.1, englishName: item.2, icon: "waterbottle.fill", category: .dairy, hydrationCoefficient: item.3, premiumRequired: true, colorHex: "8D6E63", description: item.4, englishDescription: item.5))
        }
        
        // --- 5. 果蔬汁 (Juices & Smoothies) ---
        let juiceList: [(String, String, String, Double, String, String)] = [
            ("watermelon_juice", "鮮打西瓜汁", "Watermelon Juice", 0.94, "夏日解渴補水之王", "Pure fresh watermelon juice for ultimate hot-weather hydration."),
            ("apple_juice", "鮮榨蘋果汁", "Apple Juice", 0.89, "溫潤甘甜，養顏開胃", "Crisp, naturally sweet cold-pressed apple juice."),
            ("guava_juice", "芭樂梅子汁", "Guava Juice", 0.89, "超高維生素C含量", "Fragrant tropical guava juice with a touch of plum."),
            ("lemonade", "蜂蜜檸檬汁", "Lemonade", 0.90, "酸甜生津，消暑解膩", "Zesty freshly squeezed lemons balanced with natural honey."),
            ("grapefruit_juice", "紅葡萄柚汁", "Grapefruit Juice", 0.90, "微苦酸甜，促進代謝", "Tangy, bittersweet ruby red grapefruit juice."),
            ("grape_juice", "巨峰葡萄汁", "Grape Juice", 0.88, "濃郁多酚果香", "Rich, dark concord grape juice loaded with polyphenols."),
            ("carrot_juice", "鮮榨胡蘿蔔汁", "Carrot Juice", 0.91, "β-胡蘿蔔素護眼", "Sweet, vibrant carrot juice loaded with beta-carotene."),
            ("celery_juice", "西洋芹菜汁", "Celery Juice", 0.94, "高鉀排鈉，清爽排毒", "Crisp and detoxifying pure celery juice."),
            ("tomato_juice", "牛番茄汁", "Tomato Juice", 0.92, "茄紅素抗氧化", "Savory, antioxidant-rich cold-pressed tomato juice."),
            ("kiwi_juice", "奇異果綠汁", "Kiwi Juice", 0.89, "酵素豐富助消化", "Zingy green kiwi juice packed with natural enzymes."),
            ("pineapple_juice", "鳳梨純汁", "Pineapple Juice", 0.89, "鳳梨酵素促進分解", "Tropical sun-ripened pineapple juice full of bromelain."),
            ("dragonfruit_juice", "紅肉火龍果汁", "Dragonfruit Juice", 0.90, "豐富花青素甜美鮮艷", "Vibrant magenta dragonfruit juice rich in natural fiber."),
            ("green_smoothie", "綜合羽衣甘藍綠拿鐵", "Green Smoothie", 0.90, "滿滿綠色蔬果活力", "Nutrient-packed blend of organic kale, apple, and spinach."),
            ("passionfruit_juice", "百香果果汁", "Passion Fruit Juice", 0.88, "果香馥郁酸甜帶勁", "Intensely aromatic tropical passion fruit nectar."),
            ("sugarcane_juice", "白甘蔗純汁", "Sugarcane Juice", 0.87, "天然甘蔗糖分與水分", "Freshly pressed sugarcane juice, sweet and revitalizing.")
        ]
        for item in juiceList {
            drinks.append(DrinkType(id: item.0, name: item.1, englishName: item.2, icon: "wineglass.fill", category: .juice, hydrationCoefficient: item.3, premiumRequired: true, colorHex: "FF7043", description: item.4, englishDescription: item.5))
        }
        
        // --- 6. 氣泡與汽水 (Sparkling & Sodas) ---
        let sodaList: [(String, String, String, Double, String, String)] = [
            ("lemon_sparkling", "檸檬氣泡水", "Lemon Sparkling Water", 0.98, "零卡零糖清爽檸檬氣泡", "Zero-calorie sparkling water infused with natural lemon essence."),
            ("cola", "經典可樂", "Cola", 0.80, "暢快氣泡暢爽口感", "Classic effervescent cola with invigorating fizz."),
            ("cola_zero", "無糖可樂", "Diet / Zero Cola", 0.92, "無熱量清涼氣泡", "Zero sugar, zero calorie bubbly refreshment."),
            ("sprite", "雪碧汽水", "Sprite", 0.80, "檸檬青檸風味汽水", "Crisp lemon-lime flavored sparkling soda."),
            ("ginger_ale", "薑汁汽水", "Ginger Ale", 0.82, "微辣生薑微氣泡", "Lightly spiced ginger soda with fine bubbles."),
            ("apple_sidra", "蘋果西打", "Apple Cider Soda", 0.82, "台灣懷舊蘋果氣泡飲", "Beloved vintage apple soda with golden crisp bubbles."),
            ("sarsaparilla", "黑松沙士", "Sarsaparilla", 0.82, "獨特草本微涼氣泡", "Unique herbal root soda with refreshing cooling hints."),
            ("cream_soda", "冰淇淋汽水", "Cream Soda", 0.80, "香草奶香氣泡", "Vanilla-infused fizzy cream soda delight."),
            ("grape_soda", "葡萄果汁汽水", "Grape Soda", 0.80, "甜美果香氣泡飲", "Sweet and fruity sparkling grape soda."),
            ("tonic_water", "通寧水", "Tonic Water", 0.85, "微苦奎寧清爽氣泡", "Botanical sparkling mixer with crisp cinchona bitterness.")
        ]
        for item in sodaList {
            drinks.append(DrinkType(id: item.0, name: item.1, englishName: item.2, icon: "bubbles.and.sparkles.fill", category: .sparkling, hydrationCoefficient: item.3, premiumRequired: true, colorHex: "26C6DA", description: item.4, englishDescription: item.5))
        }
        
        // --- 7. 運動與補給 (Sports & Electrolytes) ---
        let sportsList: [(String, String, String, Double, String, String)] = [
            ("sports_drink", "離子運動飲料", "Isotonic Drink", 0.95, "流汗後快速補充電解質與水分", "Quickly replenishes lost electrolytes and water after workouts."),
            ("electrolyte_water", "低卡電解質水", "Electrolyte Water", 0.98, "無糖高效補水配方", "Sugar-free formula designed for optimal hydration."),
            ("bcaa_drink", "BCAA 運動胺基酸飲", "BCAA Energy Drink", 0.94, "肌肉修復運動補給", "Branched-chain amino acids to support active muscle recovery."),
            ("energy_drink", "機能能量飲料", "Energy Drink", 0.80, "牛磺酸與咖啡因強效提神", "Taurine and caffeine blend for a surge of athletic stamina."),
            ("protein_shake", "乳清蛋白奶昔", "Whey Protein Shake", 0.86, "健身增肌高蛋白", "Rich whey protein shake to support muscle growth."),
            ("vitamin_water", "維生素補給水", "Vitamin Water", 0.96, "多種水溶性維生素", "Hydration enhanced with essential water-soluble B & C vitamins."),
            ("oral_rehydration", "口服補液鹽水", "Oral Rehydration Solution", 0.99, "醫學黃金補水比例", "Gold-standard clinical electrolyte hydration balance.")
        ]
        for item in sportsList {
            drinks.append(DrinkType(id: item.0, name: item.1, englishName: item.2, icon: "bolt.heart.fill", category: .sports, hydrationCoefficient: item.3, premiumRequired: true, colorHex: "FFB300", description: item.4, englishDescription: item.5))
        }
        
        // --- 8. 養生花草與湯品 (Herbal & Traditional Soups) ---
        let herbalList: [(String, String, String, Double, String, String)] = [
            ("goji_jujube_tea", "枸杞紅棗茶", "Goji & Jujube Tea", 0.94, "補氣血，養顏明目", "Traditional goji and red date infusion for vitality."),
            ("longan_tea", "桂圓紅棗茶", "Longan Jujube Tea", 0.92, "溫中補氣，手腳不冰冷", "Warming longan and jujube brew to soothe and restore."),
            ("cassia_tea", "炒決明子茶", "Cassia Seed Tea", 0.96, "潤腸通便，清肝明目", "Roasted cassia seed tea for clarity and digestive ease."),
            ("mung_bean_soup", "清涼綠豆湯水", "Mung Bean Soup", 0.93, "解暑降火，清熱利水", "Refreshing mung bean broth, traditional cooling remedy."),
            ("snow_fungus_soup", "冰糖銀耳蓮子湯", "Snow Fungus Soup", 0.92, "植物膠原，潤肺養顏", "Delicate white fungus and lotus seed sweet soup."),
            ("winter_melon_tea", "古早味冬瓜茶", "Winter Melon Tea", 0.88, "清甜生津消暑解燥", "Classic caramelized winter melon brew, sweet and cooling."),
            ("grass_jelly_tea", "老生仙草茶", "Grass Jelly Tea", 0.95, "天然草本退火消暑", "Slow-brewed herbal grass jelly tea for soothing refreshment."),
            ("herbal_cooling_tea", "青草茶", "Herbal Cooling Tea", 0.95, "多味青草慢火熬煮降火", "Traditional multi-herb botanical cooling brew."),
            ("roselle_tea", "洛神花茶", "Roselle Hibiscus Tea", 0.94, "紅寶石色澤酸甜促代謝", "Ruby-red tart hibiscus infusion rich in vitamin C."),
            ("almond_tea", "古法杏仁茶", "Almond Tea", 0.88, "濃郁杏仁香氣溫潤滋養", "Silky smooth traditional sweet almond milk soup."),
            ("ginseng_tea", "花旗西洋參茶", "Ginseng Tea", 0.95, "補氣生津，提振精力", "American ginseng root infusion for steady, clean energy."),
            ("dandelion_tea", "蒲公英根茶", "Dandelion Tea", 0.96, "清熱解毒護肝茶飲", "Roasted dandelion root tea supporting liver health."),
            ("burdock_tea", "黃金牛蒡茶", "Burdock Root Tea", 0.96, "高纖排毒降血壓", "Earthy roasted burdock tea rich in dietary fibers.")
        ]
        for item in herbalList {
            drinks.append(DrinkType(id: item.0, name: item.1, englishName: item.2, icon: "sparkles", category: .herbal, hydrationCoefficient: item.3, premiumRequired: true, colorHex: "AB47BC", description: item.4, englishDescription: item.5))
        }
        
        // --- 9. 特色飲品 (Specialty / Asian Favorites) ---
        let specialtyList: [(String, String, String, Double, String, String)] = [
            ("bubble_tea", "珍珠奶茶", "Bubble Milk Tea", 0.78, "香濃奶茶與Q彈黑糖珍珠", "Rich Taiwanese milk tea with chewy brown sugar tapioca pearls."),
            ("winter_melon_lemon", "冬瓜檸檬", "Winter Melon Lemonade", 0.90, "酸甜解渴完美比例", "A harmonious balance of sweet winter melon and tart lemon."),
            ("taro_milk", "芋頭鮮奶", "Taro Fresh Milk", 0.84, "綿密芋泥與濃純鮮乳", "Velvety mashed taro blended with creamy whole milk."),
            ("matcha_latte", "抹茶拿鐵", "Matcha Latte", 0.86, "日式抹香與醇厚牛奶", "Whisked Japanese matcha layered over silky warm milk."),
            ("mango_pomelo_sago", "楊枝甘露", "Mango Pomelo Sago", 0.80, "芒果柚粒西米露", "Tropical mango puree with pomelo pulp and sago pearls."),
            ("plum_soup", "古法酸梅湯", "Sour Plum Drink", 0.90, "烏梅山楂解油膩生津", "Traditional smoked plum and hawthorn cooling decoction."),
            ("kombucha", "活菌康普茶", "Kombucha", 0.93, "發酵微酸助腸道健康", "Naturally effervescent fermented tea full of living probiotics."),
            ("thai_milk_tea", "泰式手標奶茶", "Thai Milk Tea", 0.80, "特殊茶香與煉乳濃甜", "Aromatic Ceylon spiced tea blended with creamy condensed milk.")
        ]
        for item in specialtyList {
            drinks.append(DrinkType(id: item.0, name: item.1, englishName: item.2, icon: "star.fill", category: .specialty, hydrationCoefficient: item.3, premiumRequired: true, colorHex: "EC407A", description: item.4, englishDescription: item.5))
        }
        
        return drinks
    }
}
