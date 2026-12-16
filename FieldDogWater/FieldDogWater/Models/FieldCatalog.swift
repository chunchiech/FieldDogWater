//
//  FieldCatalog.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public struct FieldCatalog {
    
    // Default Free Field
    public static let defaultField = FieldScene(
        id: "field_morning_paddy",
        name: "晨光稻田",
        englishName: "Morning Paddy Field",
        description: "晨曦灑在水汪汪的稻田上，微風吹過泛起層層綠浪。",
        englishDescription: "Morning sunlight shines across the rice paddies as a gentle breeze ripples through the green fields.",
        theme: .paddy,
        skyColorHex: "81D4FA",
        groundColorHex: "43A047",
        premiumRequired: false,
        unlockedByDefault: true
    )
    
    public static let goldenWheatField = FieldScene(
        id: "field_golden_wheat",
        name: "金黃麥浪",
        englishName: "Golden Wheat Field",
        description: "夕陽染紅了漫無邊際的麥田，成熟麥穗沉甸甸地低頭。",
        englishDescription: "The setting sun paints the endless wheat field gold as the ripe wheat bows under its weight.",
        theme: .wheat,
        skyColorHex: "FFCC80",
        groundColorHex: "F9A825",
        premiumRequired: false,
        unlockedByDefault: true
    )
    
    public static let freeFields: [FieldScene] = [
        defaultField,
        goldenWheatField
    ]
    
    // 20+ Fields Catalog
    public static let allFields: [FieldScene] = [
        defaultField,
        goldenWheatField,
        FieldScene(
            id: "field_mountain_tea",
            name: "雲霧茶園",
            englishName: "Cloud Tea Plantation",
            description: "高山雲海間環抱的梯田茶樹，空氣瀰漫淡淡茶香。",
            englishDescription: "Terraced tea bushes nestled in mountain mist, where fresh tea aromas fill the brisk air.",
            theme: .tea,
            skyColorHex: "B0BEC5",
            groundColorHex: "2E7D32",
            premiumRequired: true
        ),
        FieldScene(
            id: "field_clear_creek",
            name: "溪畔綠洲",
            englishName: "Clear Creek Oasis",
            description: "清澈見底的山間溪流旁，芳草鮮美，落英繽紛。",
            englishDescription: "Beside a crystal-clear mountain stream, lush green grass and drifting blossoms create a serene oasis.",
            theme: .river,
            skyColorHex: "80DEEA",
            groundColorHex: "00897B",
            premiumRequired: true
        ),
        FieldScene(
            id: "field_sunflower",
            name: "向日葵花海",
            englishName: "Sunflower Sea",
            description: "千萬朵盛開的向日葵面向朝陽，充滿無盡活力。",
            englishDescription: "Thousands of blooming sunflowers turn toward the morning sun, radiating boundless warmth and energy.",
            theme: .flower,
            skyColorHex: "FFE082",
            groundColorHex: "FBC02D",
            premiumRequired: true
        ),
        FieldScene(
            id: "field_lotus_pond",
            name: "荷塘清趣",
            englishName: "Lotus Pond Haven",
            description: "接天蓮葉無窮碧，映日荷花別樣紅。",
            englishDescription: "Lush emerald lotus leaves stretch across the calm waters, adorned with elegant pink blooms in the sunlight.",
            theme: .river,
            skyColorHex: "B2EBF2",
            groundColorHex: "00acc1",
            premiumRequired: true
        ),
        FieldScene(
            id: "field_bamboo_path",
            name: "竹林幽徑",
            englishName: "Bamboo Sanctuary",
            description: "青翠挺拔的翠竹隨風搖曳，沙沙作響，靜謐幽深。",
            englishDescription: "Tall green bamboo sways gently in the breeze with soothing rustles along a peaceful trail.",
            theme: .bamboo,
            skyColorHex: "C8E6C9",
            groundColorHex: "388E3C",
            premiumRequired: true
        ),
        FieldScene(
            id: "field_terrace_clouds",
            name: "雲海龍脊梯田",
            englishName: "Dragon Spine Terraces",
            description: "層層疊疊如天梯的壯麗梯田，宛如大地的五線譜。",
            englishDescription: "Majestic cascading terraces rise through the clouds like nature's harmonic stairways.",
            theme: .terrace,
            skyColorHex: "90CAF9",
            groundColorHex: "558B2F",
            premiumRequired: true
        ),
        FieldScene(
            id: "field_autumn_orchard",
            name: "秋實紅玉果園",
            englishName: "Autumn Orchard",
            description: "枝頭掛滿碩大飽滿的紅果，果香四溢，喜迎豐收。",
            englishDescription: "Branches heavy with crisp red fruit, filling the autumn air with sweet harvest aromas.",
            theme: .orchard,
            skyColorHex: "FFAB91",
            groundColorHex: "D84315",
            premiumRequired: true
        ),
        FieldScene(
            id: "field_countryside_warm",
            name: "暖陽鄉居院落",
            englishName: "Sunny Farmstead",
            description: "農家小院、石磨籬笆，陽光暖暖灑在屋簷下的草堆上。",
            englishDescription: "A rustic courtyard with wooden fences and warm sunlight resting softly on the haystacks.",
            theme: .paddy,
            skyColorHex: "FFE082",
            groundColorHex: "689F38",
            premiumRequired: true
        ),
        FieldScene(
            id: "field_sunset_fishing",
            name: "暮色漁村港灣",
            englishName: "Sunset Fishing Cove",
            description: "落日餘暉倒映在寧靜水面，歸舟泊岸，波光粼粼。",
            englishDescription: "Golden twilight reflections glimmer across the tranquil harbor as fishing boats return home.",
            theme: .river,
            skyColorHex: "FF8A65",
            groundColorHex: "0277BD",
            premiumRequired: true
        ),
        FieldScene(
            id: "field_maple_grove",
            name: "楓林晚照",
            englishName: "Maple Grove Twilight",
            description: "霜葉紅於二月花，火紅楓林在秋風中翩翩起舞。",
            englishDescription: "Vibrant crimson maple leaves dance on the crisp autumn breeze in a glowing woodland.",
            theme: .orchard,
            skyColorHex: "FFCCBC",
            groundColorHex: "BF360C",
            premiumRequired: true
        ),
        FieldScene(
            id: "field_lavender_dream",
            name: "紫雨薰衣草田",
            englishName: "Lavender Dreamland",
            description: "紫色花浪隨風翻滾，如夢似幻，撫平心靈焦慮。",
            englishDescription: "Rolling waves of purple lavender drift under gentle breezes, calming the mind and soothing the spirit.",
            theme: .flower,
            skyColorHex: "D1C4E9",
            groundColorHex: "7E57C2",
            premiumRequired: true
        ),
        FieldScene(
            id: "field_sakura_blossom",
            name: "落櫻春曉山莊",
            englishName: "Cherry Blossom Valley",
            description: "粉白櫻花瓣如細雪般飄落，點綴在田間小徑與溪水上。",
            englishDescription: "Soft cherry blossom petals drift like spring snow over the winding pathways and flowing stream.",
            theme: .flower,
            skyColorHex: "F8BBD0",
            groundColorHex: "EC407A",
            premiumRequired: true
        ),
        FieldScene(
            id: "field_reed_wetlands",
            name: "蘆葦濕地白鷺",
            englishName: "Reed Wetlands",
            description: "白茫茫的蘆花如雪，水鳥翩躚起舞，生態生機勃勃。",
            englishDescription: "Silvery reed plumes sway above the tranquil marshland as graceful birds glide across the water.",
            theme: .river,
            skyColorHex: "CFD8DC",
            groundColorHex: "546E7A",
            premiumRequired: true
        ),
        FieldScene(
            id: "field_starry_night",
            name: "星空夏夜田埂",
            englishName: "Starry Night Fields",
            description: "銀河璀璨橫跨天際，螢火蟲在草叢間閃爍微光。",
            englishDescription: "A magnificent galaxy spans across the midnight sky while fireflies sparkle through the quiet grass.",
            theme: .terrace,
            skyColorHex: "1A237E",
            groundColorHex: "283593",
            premiumRequired: true
        ),
        FieldScene(
            id: "field_spring_orchard",
            name: "春風梨花雪莊",
            englishName: "Pear Blossom Orchard",
            description: "千樹萬樹梨花開，潔白如雪，清香醉人。",
            englishDescription: "Blossoming pear trees blanket the orchard in pristine white blossoms, accompanied by sweet scents.",
            theme: .orchard,
            skyColorHex: "E1F5FE",
            groundColorHex: "81C784",
            premiumRequired: true
        ),
        FieldScene(
            id: "field_desert_spring",
            name: "綠洲月牙泉",
            englishName: "Crescent Oasis",
            description: "黃沙漫漫中的一汪碧水，頑強綻放的生命綠意。",
            englishDescription: "A shimmering emerald spring hidden amidst vast rolling dunes, vibrant with life.",
            theme: .river,
            skyColorHex: "FFE082",
            groundColorHex: "00838F",
            premiumRequired: true
        ),
        FieldScene(
            id: "field_winter_snow",
            name: "雪霽初晴原野",
            englishName: "Winter Wonderland",
            description: "銀裝素裹的大地在初升朝陽下閃耀著鑽石般的晶瑩光芒。",
            englishDescription: "A pristine blanket of white snow glistens like diamonds beneath the morning sunrise.",
            theme: .paddy,
            skyColorHex: "E0F7FA",
            groundColorHex: "90A4AE",
            premiumRequired: true
        ),
        FieldScene(
            id: "field_ancient_moss",
            name: "古樹青苔幽谷",
            englishName: "Ancient Moss Valley",
            description: "千年老樹垂下綠藤，厚厚青苔如綠色地毯般柔軟濕潤。",
            englishDescription: "Ancient towering trees draped in vines, carpeted by soft lush moss in a verdant hidden valley.",
            theme: .bamboo,
            skyColorHex: "DCEDC8",
            groundColorHex: "33691E",
            premiumRequired: true
        ),
        FieldScene(
            id: "field_blooming_farm",
            name: "百花盛放農莊",
            englishName: "Blooming Cottage",
            description: "四季百花齊放，蜂飛蝶舞，熱鬧非凡的歡樂田園。",
            englishDescription: "A vibrant country farm with blossoms blooming year-round, buzzing with bees and fluttering butterflies.",
            theme: .flower,
            skyColorHex: "FFF9C4",
            groundColorHex: "43A047",
            premiumRequired: true
        )
    ]
    
    public static func field(for id: String?) -> FieldScene {
        guard let id = id else { return defaultField }
        if let found = allFields.first(where: { $0.id == id }) {
            return found
        }
        return defaultField
    }
}
