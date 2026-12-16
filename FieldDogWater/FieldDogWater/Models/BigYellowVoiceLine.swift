//
//  BigYellowVoiceLine.swift
//  FieldDogWater
//
//  Created by Antigravity on 2026/11/4.
//

import Foundation

/// Voice line category for Da Huang (大黃) companion
public enum VoiceCategory: String, CaseIterable, Codable, Sendable {
    case greeting       // 5 lines: Opening app, welcome
    case petting        // 10 lines: Touching head, ears, body, belly, combo
    case drinking       // 8 lines: Drinking water feedback
    case reminder       // 6 lines: Hydration reminders
    case celebration    // 5 lines: 100% daily goal achievement
    case sleepWakeup    // 6 lines: Idle sleep, yawning, waking up
}

/// Strict priority hierarchy for voice playback
/// Order: celebration (100) > drinking (90) > greeting (80) > conversation (70) > petting (50) > reminder (30) > idle (10)
public enum VoicePriority: Int, Comparable, Codable, Sendable {
    case idle = 10
    case sleepWakeup = 15
    case reminder = 30
    case petting = 50
    case conversation = 70
    case greeting = 80
    case drinking = 90
    case celebration = 100
    
    public static func < (lhs: VoicePriority, rhs: VoicePriority) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

/// Metadata and localization mapping for a single Big Yellow voice line.
/// 100% offline, native Apple Speech Synthesizer companion voice.
public struct BigYellowVoiceLine: Identifiable, Equatable, Hashable, Sendable {
    public let id: String
    public let category: VoiceCategory
    public let priority: VoicePriority
    public let audioFileName: String
    public let subtitleZh: String
    public let subtitleEn: String
    
    public init(
        id: String,
        category: VoiceCategory,
        priority: VoicePriority,
        audioFileName: String = "",
        subtitleZh: String,
        subtitleEn: String
    ) {
        self.id = id
        self.category = category
        self.priority = priority
        self.audioFileName = audioFileName.isEmpty ? "\(id).m4a" : audioFileName
        self.subtitleZh = subtitleZh
        self.subtitleEn = subtitleEn
    }
    
    /// Localized subtitle text according to the current app language
    public var localizedSubtitle: String {
        LocaleHelper.isEnglish ? subtitleEn : subtitleZh
    }
    
    /// Backward-compatibility helper for tests and diagnostics
    public var hasRealAudio: Bool {
        false
    }
}

/// Pre-reserved catalog containing all 40 Big Yellow voice lines.
public enum BigYellowVoiceCatalog {
    
    // MARK: - 1. Greeting (5 lines, priority 80)
    public static let greeting01 = BigYellowVoiceLine(
        id: "by_greeting_01",
        category: .greeting,
        priority: .greeting,
        subtitleZh: "主人～你回來啦！大黃好想你喔！",
        subtitleEn: "Master~ You're back! Big Yellow missed you so much!"
    )
    public static let greeting02 = BigYellowVoiceLine(
        id: "by_greeting_02",
        category: .greeting,
        priority: .greeting,
        subtitleZh: "汪～我好開心，大黃等你很久了！",
        subtitleEn: "Woof~ I'm so happy, Big Yellow has been waiting for you!"
    )
    public static let greeting03 = BigYellowVoiceLine(
        id: "by_greeting_03",
        category: .greeting,
        priority: .greeting,
        subtitleZh: "早安呀～伸個大懶腰，準備好喝水了嗎？",
        subtitleEn: "Good morning! Big stretch, ready to drink water?"
    )
    public static let greeting04 = BigYellowVoiceLine(
        id: "by_greeting_04",
        category: .greeting,
        priority: .greeting,
        subtitleZh: "嘿嘿，看到主人，大黃最開心了！",
        subtitleEn: "Hehe, seeing master makes Big Yellow the happiest!"
    )
    public static let greeting05 = BigYellowVoiceLine(
        id: "by_greeting_05",
        category: .greeting,
        priority: .greeting,
        subtitleZh: "主人辛苦了！和大黃一起坐下來喝口水吧～",
        subtitleEn: "Good work master! Sit down and have some water with Big Yellow~"
    )
    
    // MARK: - 2. Petting (10 lines, priority 50)
    public static let petting01 = BigYellowVoiceLine(
        id: "by_petting_01",
        category: .petting,
        priority: .petting,
        subtitleZh: "好舒服喔～最喜歡主人摸摸了！",
        subtitleEn: "That feels so good~ I love master's gentle pets the most!"
    )
    public static let petting02 = BigYellowVoiceLine(
        id: "by_petting_02",
        category: .petting,
        priority: .petting,
        subtitleZh: "嘿嘿，再摸摸我嘛！",
        subtitleEn: "Hehe, pet me more please!"
    )
    public static let petting03 = BigYellowVoiceLine(
        id: "by_petting_03",
        category: .petting,
        priority: .petting,
        subtitleZh: "呼嚕嚕～摸頭最舒服了，最喜歡主人了！",
        subtitleEn: "Purr~ Head pets feel the best, I love you master!"
    )
    public static let petting04 = BigYellowVoiceLine(
        id: "by_petting_04",
        category: .petting,
        priority: .petting,
        subtitleZh: "哇，耳朵癢癢的～嘻嘻，好舒服喔！",
        subtitleEn: "Whoa, my ears tickle~ Hehe, that feels so nice!"
    )
    public static let petting05 = BigYellowVoiceLine(
        id: "by_petting_05",
        category: .petting,
        priority: .petting,
        subtitleZh: "汪～我好開心！尾巴都停不下來了啦！",
        subtitleEn: "Woof~ I'm so happy! My tail won't stop wagging!"
    )
    public static let petting06 = BigYellowVoiceLine(
        id: "by_petting_06",
        category: .petting,
        priority: .petting,
        subtitleZh: "蹭蹭～主人手手好溫暖，最喜歡黏著你了！",
        subtitleEn: "Nuzzle~ Master's hands are so warm, I love sticking by you!"
    )
    public static let petting07 = BigYellowVoiceLine(
        id: "by_petting_07",
        category: .petting,
        priority: .petting,
        subtitleZh: "大黃翻肚肚投降啦！嘿嘿，好癢好癢喔！",
        subtitleEn: "Big Yellow belly roll surrender! Hehe, so ticklish!"
    )
    public static let petting08 = BigYellowVoiceLine(
        id: "by_petting_08",
        category: .petting,
        priority: .petting,
        subtitleZh: "耳朵動一動～大黃聽到主人最溫柔的心跳聲了！",
        subtitleEn: "Ear wiggle~ Big Yellow heard master's gentle heartbeat!"
    )
    public static let petting09 = BigYellowVoiceLine(
        id: "by_petting_09",
        category: .petting,
        priority: .petting,
        subtitleZh: "跳一跳、蹦一蹦，和大黃一起活力滿滿！",
        subtitleEn: "Hop and bounce, full of energy together with Big Yellow!"
    )
    public static let petting10 = BigYellowVoiceLine(
        id: "by_petting_10",
        category: .petting,
        priority: .petting,
        subtitleZh: "汪嗚～主人摸摸大黃，大黃陪主人多喝水喔！",
        subtitleEn: "Awoo~ Master pets Big Yellow, Big Yellow helps master drink water!"
    )
    
    // MARK: - 3. Drinking (8 lines, priority 90)
    public static let drinking01 = BigYellowVoiceLine(
        id: "by_drinking_01",
        category: .drinking,
        priority: .drinking,
        subtitleZh: "耶！今天也喝到水了！",
        subtitleEn: "Yay! Drank water today too!"
    )
    public static let drinking02 = BigYellowVoiceLine(
        id: "by_drinking_02",
        category: .drinking,
        priority: .drinking,
        subtitleZh: "咕嚕咕嚕～大口喝水最健康了，主人好棒！",
        subtitleEn: "Gulp gulp~ Big sips are the healthiest, great job master!"
    )
    public static let drinking03 = BigYellowVoiceLine(
        id: "by_drinking_03",
        category: .drinking,
        priority: .drinking,
        subtitleZh: "哇！又喝下一杯好水，身體水噹噹的！",
        subtitleEn: "Wow! Another cup down, body is glowing!"
    )
    public static let drinking04 = BigYellowVoiceLine(
        id: "by_drinking_04",
        category: .drinking,
        priority: .drinking,
        subtitleZh: "嘿嘿～喝水成功！大黃為你開心地轉圈圈！",
        subtitleEn: "Hehe~ Hydration success! Big Yellow spins in circles for you!"
    )
    public static let drinking05 = BigYellowVoiceLine(
        id: "by_drinking_05",
        category: .drinking,
        priority: .drinking,
        subtitleZh: "乾杯！主人記得喝水，大黃心裡甜滋滋的！",
        subtitleEn: "Cheers! When master drinks water, Big Yellow feels so warm inside!"
    )
    public static let drinking06 = BigYellowVoiceLine(
        id: "by_drinking_06",
        category: .drinking,
        priority: .drinking,
        subtitleZh: "大口喝水，元氣加倍！主人最厲害了～",
        subtitleEn: "Big sips of water, double the energy! Master is the best~"
    )
    public static let drinking07 = BigYellowVoiceLine(
        id: "by_drinking_07",
        category: .drinking,
        priority: .drinking,
        subtitleZh: "汪汪！又完成一次補水，大黃跳起來為你拍拍手！",
        subtitleEn: "Woof woof! Another drink logged, Big Yellow applauds you!"
    )
    public static let drinking08 = BigYellowVoiceLine(
        id: "by_drinking_08",
        category: .drinking,
        priority: .drinking,
        subtitleZh: "耶～養成喝水好習慣，主人今天也超級棒！",
        subtitleEn: "Yay~ Great hydration habits, master is super awesome today!"
    )
    
    // MARK: - 4. Reminder (6 lines, priority 30)
    public static let reminder01 = BigYellowVoiceLine(
        id: "by_reminder_01",
        category: .reminder,
        priority: .reminder,
        subtitleZh: "主人，記得喝水喔！",
        subtitleEn: "Master, remember to drink water!"
    )
    public static let reminder02 = BigYellowVoiceLine(
        id: "by_reminder_02",
        category: .reminder,
        priority: .reminder,
        subtitleZh: "大黃的水盆都快喝光了，主人也快喝一口吧！",
        subtitleEn: "Big Yellow's bowl is almost empty, have a sip too master!"
    )
    public static let reminder03 = BigYellowVoiceLine(
        id: "by_reminder_03",
        category: .reminder,
        priority: .reminder,
        subtitleZh: "汪嗚～嘴巴有沒有乾乾的？大黃提醒你該喝水囉！",
        subtitleEn: "Awoo~ Feeling thirsty? Big Yellow reminds you to hydrate!"
    )
    public static let reminder04 = BigYellowVoiceLine(
        id: "by_reminder_04",
        category: .reminder,
        priority: .reminder,
        subtitleZh: "忙碌之餘，記得喝杯溫水休息一下喔！",
        subtitleEn: "Amidst your busy day, take a warm sip and rest a bit!"
    )
    public static let reminder05 = BigYellowVoiceLine(
        id: "by_reminder_05",
        category: .reminder,
        priority: .reminder,
        subtitleZh: "多喝水身體好，大黃最在乎主人的健康了！",
        subtitleEn: "Drinking water keeps you healthy, Big Yellow cares about you most!"
    )
    public static let reminder06 = BigYellowVoiceLine(
        id: "by_reminder_06",
        category: .reminder,
        priority: .reminder,
        subtitleZh: "滴答滴答～喝水時間到囉！快端起水杯咕嚕一口！",
        subtitleEn: "Tick tock~ Hydration time! Pick up your cup and take a gulp!"
    )
    
    // MARK: - 5. Celebration (5 lines, priority 100)
    public static let celebration01 = BigYellowVoiceLine(
        id: "by_celebration_01",
        category: .celebration,
        priority: .celebration,
        subtitleZh: "太神啦！今日喝水目標達成！大黃為你放煙火慶祝！",
        subtitleEn: "Incredible! Today's water goal reached! Fireworks celebration!"
    )
    public static let celebration02 = BigYellowVoiceLine(
        id: "by_celebration_02",
        category: .celebration,
        priority: .celebration,
        subtitleZh: "哇哇哇！百分之百完成！主人今天超級無敵棒！",
        subtitleEn: "Woah! 100% completed! Master was super invincible today!"
    )
    public static let celebration03 = BigYellowVoiceLine(
        id: "by_celebration_03",
        category: .celebration,
        priority: .celebration,
        subtitleZh: "汪汪汪！目標大成功！大黃最崇拜持之以恆的主人了！",
        subtitleEn: "Woof woof! Goal success! Big Yellow admires your persistence!"
    )
    public static let celebration04 = BigYellowVoiceLine(
        id: "by_celebration_04",
        category: .celebration,
        priority: .celebration,
        subtitleZh: "耶～今日滿分通關！身體喝飽水，明天繼續元氣滿滿！",
        subtitleEn: "Yay~ Perfect score today! Fully hydrated, full of energy tomorrow!"
    )
    public static let celebration05 = BigYellowVoiceLine(
        id: "by_celebration_05",
        category: .celebration,
        priority: .celebration,
        subtitleZh: "恭喜主人達成目標！大黃送你一顆超級大愛心～",
        subtitleEn: "Congrats master on reaching your goal! Big Yellow sends you a giant heart~"
    )
    
    // MARK: - 6. Sleep & Wakeup (6 lines, priority 15)
    public static let sleep01 = BigYellowVoiceLine(
        id: "by_sleep_01",
        category: .sleepWakeup,
        priority: .sleepWakeup,
        subtitleZh: "晚安啦，明天也要來找我喔！",
        subtitleEn: "Good night, come find me tomorrow too!"
    )
    public static let sleep02 = BigYellowVoiceLine(
        id: "by_sleep_02",
        category: .sleepWakeup,
        priority: .sleepWakeup,
        subtitleZh: "哈～呼～大黃有點想睡覺了，主人也別太累喔⋯",
        subtitleEn: "Yawn~ Big Yellow is getting sleepy, don't overwork yourself master..."
    )
    public static let sleep03 = BigYellowVoiceLine(
        id: "by_sleep_03",
        category: .sleepWakeup,
        priority: .sleepWakeup,
        subtitleZh: "呼嚕嚕⋯呼嚕嚕⋯大黃在夢裡和大黃一起喝水喔⋯",
        subtitleEn: "Zzz... Purr... Big Yellow is dreaming of drinking water with master..."
    )
    public static let sleep04 = BigYellowVoiceLine(
        id: "by_sleep_04",
        category: .sleepWakeup,
        priority: .sleepWakeup,
        subtitleZh: "哇啊～伸個懶腰！大黃睡飽醒來了，主人早安！",
        subtitleEn: "Woah~ Big stretch! Big Yellow woke up, good morning master!"
    )
    public static let sleep05 = BigYellowVoiceLine(
        id: "by_sleep_05",
        category: .sleepWakeup,
        priority: .sleepWakeup,
        subtitleZh: "唔？被主人輕輕摸醒了，大黃好開心喔～",
        subtitleEn: "Hm? Gently woken up by master's pet, Big Yellow is so happy~"
    )
    public static let sleep06 = BigYellowVoiceLine(
        id: "by_sleep_06",
        category: .sleepWakeup,
        priority: .sleepWakeup,
        subtitleZh: "起床第一件事，先和大黃喝杯溫水開開胃吧！",
        subtitleEn: "First thing upon waking up: drink warm water with Big Yellow!"
    )
    
    // MARK: - All 40 Lines
    public static let allLines: [BigYellowVoiceLine] = [
        // Greeting (5)
        greeting01, greeting02, greeting03, greeting04, greeting05,
        // Petting (10)
        petting01, petting02, petting03, petting04, petting05,
        petting06, petting07, petting08, petting09, petting10,
        // Drinking (8)
        drinking01, drinking02, drinking03, drinking04,
        drinking05, drinking06, drinking07, drinking08,
        // Reminder (6)
        reminder01, reminder02, reminder03, reminder04, reminder05, reminder06,
        // Celebration (5)
        celebration01, celebration02, celebration03, celebration04, celebration05,
        // Sleep/Wakeup (6)
        sleep01, sleep02, sleep03, sleep04, sleep05, sleep06
    ]
    
    /// Returns all voice lines for a given category
    public static func lines(for category: VoiceCategory) -> [BigYellowVoiceLine] {
        allLines.filter { $0.category == category }
    }
    
    /// Finds a specific line by unique ID
    public static func line(byId id: String) -> BigYellowVoiceLine? {
        allLines.first { $0.id == id }
    }
    
    /// Randomly picks a line for a given category, optionally excluding recently used IDs
    public static func randomLine(for category: VoiceCategory, excludingIds: Set<String> = []) -> BigYellowVoiceLine? {
        let pool = lines(for: category)
        let available = pool.filter { !excludingIds.contains($0.id) }
        return (available.isEmpty ? pool : available).randomElement()
    }
}
