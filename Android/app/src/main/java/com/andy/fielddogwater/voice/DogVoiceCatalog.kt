package com.andy.fielddogwater.voice

/**
 * Category enum matching iOS VoiceCategory.
 */
enum class VoiceCategory(val rawValue: String) {
    GREETING("greeting"),
    PETTING("petting"),
    DRINKING("drinking"),
    REMINDER("reminder"),
    CELEBRATION("celebration"),
    SLEEP_WAKEUP("sleepWakeup")
}

/**
 * Priority values matching iOS VoicePriority.
 */
object VoicePriority {
    const val IDLE = 10
    const val SLEEP_WAKEUP = 15
    const val REMINDER = 30
    const val PETTING = 50
    const val CONVERSATION = 70
    const val GREETING = 80
    const val DRINKING = 90
    const val CELEBRATION = 100
}

/**
 * Metadata representation of a companion dog voice line.
 * Fully unifies the 40 Big Yellow voice lines with Android DogVoiceEvents and iOS BigYellowVoiceCatalog.
 */
data class CompanionVoiceLine(
    val id: String,
    val category: VoiceCategory = VoiceCategory.GREETING,
    val priority: Int = VoicePriority.PETTING,
    val event: DogVoiceEvent,
    val subtitleZh: String,
    val subtitleEn: String,
    val audioFileName: String = "$id.m4a"
) {
    // Secondary constructor for convenience
    constructor(
        id: String,
        event: DogVoiceEvent,
        subtitleZh: String,
        subtitleEn: String,
        audioFileName: String = "$id.m4a"
    ) : this(
        id = id,
        category = VoiceCategory.GREETING,
        priority = VoicePriority.PETTING,
        event = event,
        subtitleZh = subtitleZh,
        subtitleEn = subtitleEn,
        audioFileName = audioFileName
    )

    fun localizedSubtitle(isEnglish: Boolean): String = if (isEnglish) subtitleEn else subtitleZh
}

/**
 * Pre-reserved catalog containing all 40 Big Yellow companion voice lines across 6 categories.
 * Matches iOS BigYellowVoiceCatalog exactly for 100% cross-platform parity.
 */
object DogVoiceCatalog {

    // MARK: - 1. Greeting (5 lines, priority 80)
    val greeting01 = CompanionVoiceLine("by_greeting_01", VoiceCategory.GREETING, VoicePriority.GREETING, DogVoiceEvent.DOG_TAP, "主人～你回來啦！大黃好想你喔！", "Master~ You're back! Big Yellow missed you so much!")
    val greeting02 = CompanionVoiceLine("by_greeting_02", VoiceCategory.GREETING, VoicePriority.GREETING, DogVoiceEvent.DOG_TAP, "汪～我好開心，大黃等你很久了！", "Woof~ I'm so happy, Big Yellow has been waiting for you!")
    val greeting03 = CompanionVoiceLine("by_greeting_03", VoiceCategory.GREETING, VoicePriority.GREETING, DogVoiceEvent.DOG_TAP, "早安呀～伸個大懶腰，準備好喝水了嗎？", "Good morning! Big stretch, ready to drink water?")
    val greeting04 = CompanionVoiceLine("by_greeting_04", VoiceCategory.GREETING, VoicePriority.GREETING, DogVoiceEvent.DOG_TAP, "嘿嘿，看到主人，大黃最開心了！", "Hehe, seeing master makes Big Yellow the happiest!")
    val greeting05 = CompanionVoiceLine("by_greeting_05", VoiceCategory.GREETING, VoicePriority.GREETING, DogVoiceEvent.DOG_TAP, "主人辛苦了！和大黃一起坐下來喝口水吧～", "Good work master! Sit down and have some water with Big Yellow~")

    // MARK: - 2. Petting (10 lines, priority 50)
    val petting01 = CompanionVoiceLine("by_petting_01", VoiceCategory.PETTING, VoicePriority.PETTING, DogVoiceEvent.DOG_TAP, "好舒服喔～最喜歡主人摸摸了！", "That feels so good~ I love master's gentle pets the most!")
    val petting02 = CompanionVoiceLine("by_petting_02", VoiceCategory.PETTING, VoicePriority.PETTING, DogVoiceEvent.DOG_TAP, "嘿嘿，再摸摸我嘛！", "Hehe, pet me more please!")
    val petting03 = CompanionVoiceLine("by_petting_03", VoiceCategory.PETTING, VoicePriority.PETTING, DogVoiceEvent.DOG_TAP, "呼嚕嚕～摸頭最舒服了，最喜歡主人了！", "Purr~ Head pets feel the best, I love you master!")
    val petting04 = CompanionVoiceLine("by_petting_04", VoiceCategory.PETTING, VoicePriority.PETTING, DogVoiceEvent.DOG_TAP, "哇，耳朵癢癢的～嘻嘻，好舒服喔！", "Whoa, my ears tickle~ Hehe, that feels so nice!")
    val petting05 = CompanionVoiceLine("by_petting_05", VoiceCategory.PETTING, VoicePriority.PETTING, DogVoiceEvent.DOG_TAP, "汪～我好開心！尾巴都停不下來了啦！", "Woof~ I'm so happy! My tail won't stop wagging!")
    val petting06 = CompanionVoiceLine("by_petting_06", VoiceCategory.PETTING, VoicePriority.PETTING, DogVoiceEvent.DOG_TAP, "蹭蹭～主人手手好溫暖，最喜歡黏著你了！", "Nuzzle~ Master's hands are so warm, I love sticking by you!")
    val petting07 = CompanionVoiceLine("by_petting_07", VoiceCategory.PETTING, VoicePriority.PETTING, DogVoiceEvent.DOG_TAP, "大黃翻肚肚投降啦！嘿嘿，好癢好癢喔！", "Big Yellow belly roll surrender! Hehe, so ticklish!")
    val petting08 = CompanionVoiceLine("by_petting_08", VoiceCategory.PETTING, VoicePriority.PETTING, DogVoiceEvent.DOG_TAP, "耳朵動一動～大黃聽到主人最溫柔的心跳聲了！", "Ear wiggle~ Big Yellow heard master's gentle heartbeat!")
    val petting09 = CompanionVoiceLine("by_petting_09", VoiceCategory.PETTING, VoicePriority.PETTING, DogVoiceEvent.DOG_TAP, "跳一跳、蹦一蹦，和大黃一起活力滿滿！", "Hop and bounce, full of energy together with Big Yellow!")
    val petting10 = CompanionVoiceLine("by_petting_10", VoiceCategory.PETTING, VoicePriority.PETTING, DogVoiceEvent.DOG_TAP, "汪嗚～主人摸摸大黃，大黃陪主人多喝水喔！", "Awoo~ Master pets Big Yellow, Big Yellow helps master drink water!")

    // MARK: - 3. Drinking (8 lines, priority 90)
    val drinking01 = CompanionVoiceLine("by_drinking_01", VoiceCategory.DRINKING, VoicePriority.DRINKING, DogVoiceEvent.WATER_RECORDED, "耶！今天也喝到水了！", "Yay! Drank water today too!")
    val drinking02 = CompanionVoiceLine("by_drinking_02", VoiceCategory.DRINKING, VoicePriority.DRINKING, DogVoiceEvent.WATER_RECORDED, "咕嚕咕嚕～大口喝水最健康了，主人好棒！", "Gulp gulp~ Big sips are the healthiest, great job master!")
    val drinking03 = CompanionVoiceLine("by_drinking_03", VoiceCategory.DRINKING, VoicePriority.DRINKING, DogVoiceEvent.WATER_RECORDED, "哇！又喝下一杯好水，身體水噹噹的！", "Wow! Another cup down, body is glowing!")
    val drinking04 = CompanionVoiceLine("by_drinking_04", VoiceCategory.DRINKING, VoicePriority.DRINKING, DogVoiceEvent.WATER_RECORDED, "嘿嘿～喝水成功！大黃為你開心地轉圈圈！", "Hehe~ Hydration success! Big Yellow spins in circles for you!")
    val drinking05 = CompanionVoiceLine("by_drinking_05", VoiceCategory.DRINKING, VoicePriority.DRINKING, DogVoiceEvent.QUICK_ADD_SUCCESS, "乾杯！主人記得喝水，大黃心裡甜滋滋的！", "Cheers! When master drinks water, Big Yellow feels so warm inside!")
    val drinking06 = CompanionVoiceLine("by_drinking_06", VoiceCategory.DRINKING, VoicePriority.DRINKING, DogVoiceEvent.QUICK_ADD_SUCCESS, "大口喝水，元氣加倍！主人最厲害了～", "Big sips of water, double the energy! Master is the best~")
    val drinking07 = CompanionVoiceLine("by_drinking_07", VoiceCategory.DRINKING, VoicePriority.DRINKING, DogVoiceEvent.QUICK_ADD_SUCCESS, "汪汪！又完成一次補水，大黃跳起來為你拍拍手！", "Woof woof! Another drink logged, Big Yellow applauds you!")
    val drinking08 = CompanionVoiceLine("by_drinking_08", VoiceCategory.DRINKING, VoicePriority.DRINKING, DogVoiceEvent.QUICK_ADD_SUCCESS, "耶～養成喝水好習慣，主人今天也超級棒！", "Yay~ Great hydration habits, master is super awesome today!")

    // MARK: - 4. Reminder (6 lines, priority 30)
    val reminder01 = CompanionVoiceLine("by_reminder_01", VoiceCategory.REMINDER, VoicePriority.REMINDER, DogVoiceEvent.WATER_REMINDER, "主人，記得喝水喔！", "Master, remember to drink water!")
    val reminder02 = CompanionVoiceLine("by_reminder_02", VoiceCategory.REMINDER, VoicePriority.REMINDER, DogVoiceEvent.WATER_REMINDER, "大黃的水盆都快喝光了，主人也快喝一口吧！", "Big Yellow's bowl is almost empty, have a sip too master!")
    val reminder03 = CompanionVoiceLine("by_reminder_03", VoiceCategory.REMINDER, VoicePriority.REMINDER, DogVoiceEvent.WATER_REMINDER, "汪嗚～嘴巴有沒有乾乾的？大黃提醒你該喝水囉！", "Awoo~ Feeling thirsty? Big Yellow reminds you to hydrate!")
    val reminder04 = CompanionVoiceLine("by_reminder_04", VoiceCategory.REMINDER, VoicePriority.REMINDER, DogVoiceEvent.WATER_REMINDER, "忙碌之餘，記得喝杯溫水休息一下喔！", "Amidst your busy day, take a warm sip and rest a bit!")
    val reminder05 = CompanionVoiceLine("by_reminder_05", VoiceCategory.REMINDER, VoicePriority.REMINDER, DogVoiceEvent.WATER_REMINDER, "多喝水身體好，大黃最在乎主人的健康了！", "Drinking water keeps you healthy, Big Yellow cares about you most!")
    val reminder06 = CompanionVoiceLine("by_reminder_06", VoiceCategory.REMINDER, VoicePriority.REMINDER, DogVoiceEvent.WATER_REMINDER, "滴答滴答～喝水時間到囉！快端起水杯咕嚕一口！", "Tick tock~ Hydration time! Pick up your cup and take a gulp!")

    // MARK: - 5. Celebration (5 lines, priority 100)
    val celebration01 = CompanionVoiceLine("by_celebration_01", VoiceCategory.CELEBRATION, VoicePriority.CELEBRATION, DogVoiceEvent.WATER_GOAL_COMPLETED, "太神啦！今日喝水目標達成！大黃為你放煙火慶祝！", "Incredible! Today's water goal reached! Fireworks celebration!")
    val celebration02 = CompanionVoiceLine("by_celebration_02", VoiceCategory.CELEBRATION, VoicePriority.CELEBRATION, DogVoiceEvent.WATER_GOAL_COMPLETED, "哇哇哇！百分之百完成！主人今天超級無敵棒！", "Woah! 100% completed! Master was super invincible today!")
    val celebration03 = CompanionVoiceLine("by_celebration_03", VoiceCategory.CELEBRATION, VoicePriority.CELEBRATION, DogVoiceEvent.WATER_GOAL_COMPLETED, "汪汪汪！目標大成功！大黃最崇拜持之以恆的主人了！", "Woof woof! Goal success! Big Yellow admires your persistence!")
    val celebration04 = CompanionVoiceLine("by_celebration_04", VoiceCategory.CELEBRATION, VoicePriority.CELEBRATION, DogVoiceEvent.WATER_GOAL_COMPLETED, "耶～今日滿分通關！身體喝飽水，明天繼續元氣滿滿！", "Yay~ Perfect score today! Fully hydrated, full of energy tomorrow!")
    val celebration05 = CompanionVoiceLine("by_celebration_05", VoiceCategory.CELEBRATION, VoicePriority.CELEBRATION, DogVoiceEvent.WATER_GOAL_COMPLETED, "恭喜主人達成目標！大黃送你一顆超級大愛心～", "Congrats master on reaching your goal! Big Yellow sends you a giant heart~")

    // MARK: - 6. Sleep & Wakeup (6 lines, priority 15)
    val sleep01 = CompanionVoiceLine("by_sleep_01", VoiceCategory.SLEEP_WAKEUP, VoicePriority.SLEEP_WAKEUP, DogVoiceEvent.ENCOURAGEMENT, "晚安啦，明天也要來找我喔！", "Good night, come find me tomorrow too!")
    val sleep02 = CompanionVoiceLine("by_sleep_02", VoiceCategory.SLEEP_WAKEUP, VoicePriority.SLEEP_WAKEUP, DogVoiceEvent.ENCOURAGEMENT, "哈～呼～大黃有點想睡覺了，主人也別太累喔⋯", "Yawn~ Big Yellow is getting sleepy, don't overwork yourself master...")
    val sleep03 = CompanionVoiceLine("by_sleep_03", VoiceCategory.SLEEP_WAKEUP, VoicePriority.SLEEP_WAKEUP, DogVoiceEvent.ENCOURAGEMENT, "呼嚕嚕⋯呼嚕嚕⋯大黃在夢裡和大黃一起喝水喔⋯", "Zzz... Purr... Big Yellow is dreaming of drinking water with master...")
    val sleep04 = CompanionVoiceLine("by_sleep_04", VoiceCategory.SLEEP_WAKEUP, VoicePriority.SLEEP_WAKEUP, DogVoiceEvent.ENCOURAGEMENT, "哇啊～伸個懶腰！大黃睡飽醒來了，主人早安！", "Woah~ Big stretch! Big Yellow woke up, good morning master!")
    val sleep05 = CompanionVoiceLine("by_sleep_05", VoiceCategory.SLEEP_WAKEUP, VoicePriority.SLEEP_WAKEUP, DogVoiceEvent.ENCOURAGEMENT, "唔？被主人輕輕摸醒了，大黃好開心喔～", "Hm? Gently woken up by master's pet, Big Yellow is so happy~")
    val sleep06 = CompanionVoiceLine("by_sleep_06", VoiceCategory.SLEEP_WAKEUP, VoicePriority.SLEEP_WAKEUP, DogVoiceEvent.ENCOURAGEMENT, "起床第一件事，先和大黃喝杯溫水開開胃吧！", "First thing upon waking up: drink warm water with Big Yellow!")

    // All 40 iOS Big Yellow Voice Lines
    val allLines: List<CompanionVoiceLine> = listOf(
        greeting01, greeting02, greeting03, greeting04, greeting05,
        petting01, petting02, petting03, petting04, petting05,
        petting06, petting07, petting08, petting09, petting10,
        drinking01, drinking02, drinking03, drinking04,
        drinking05, drinking06, drinking07, drinking08,
        reminder01, reminder02, reminder03, reminder04, reminder05, reminder06,
        celebration01, celebration02, celebration03, celebration04, celebration05,
        sleep01, sleep02, sleep03, sleep04, sleep05, sleep06
    )

    private val linesById: Map<String, CompanionVoiceLine> = allLines.associateBy { it.id }

    fun findLine(id: String): CompanionVoiceLine? = linesById[id]

    fun linesForCategory(category: VoiceCategory): List<CompanionVoiceLine> {
        return allLines.filter { it.category == category }
    }

    fun linesForEvent(event: DogVoiceEvent): List<CompanionVoiceLine> {
        return allLines.filter { it.event == event }
    }

    fun randomLineForEvent(event: DogVoiceEvent): CompanionVoiceLine? {
        val pool = linesForEvent(event)
        return pool.randomOrNull()
    }
}
