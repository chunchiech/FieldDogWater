package com.andy.fielddogwater.voice

import android.content.Context
import androidx.annotation.StringRes
import com.andy.fielddogwater.R
import java.util.Locale
import kotlin.random.Random

/**
 * Repository of localized companion dog voice lines.
 * Strictly decoupled from UI Composables.
 */
object DogVoiceLines {

    data class VoiceLineSet(
        val stringResIds: List<Int>,
        val fallbackLinesZh: List<String>,
        val fallbackLinesEn: List<String>
    )

    private val linesMap: Map<DogVoiceEvent, VoiceLineSet> = mapOf(
        DogVoiceEvent.DOG_TAP to VoiceLineSet(
            stringResIds = listOf(
                R.string.voice_dog_tap_1,
                R.string.voice_dog_tap_2,
                R.string.voice_dog_tap_3,
                R.string.voice_dog_tap_4
            ),
            fallbackLinesZh = listOf(
                "汪！今天也要記得多喝水喔！",
                "搖尾巴！我在稻田邊一直陪著你呢！",
                "摸摸頭真舒服～咕嚕咕嚕，你今天喝水了嗎？",
                "汪汪！稻苗在長大，我們也要補充水分喔！"
            ),
            fallbackLinesEn = listOf(
                "Woof! Remember to stay hydrated today!",
                "Wags tail! I'm always here cheering for you in the fields!",
                "Paws up! A sip of fresh water keeps us energetic!",
                "Woof woof! I'm so happy you're here with me!"
            )
        ),
        DogVoiceEvent.WATER_RECORDED to VoiceLineSet(
            stringResIds = listOf(
                R.string.voice_water_recorded_1,
                R.string.voice_water_recorded_2,
                R.string.voice_water_recorded_3,
                R.string.voice_water_recorded_4
            ),
            fallbackLinesZh = listOf(
                "太棒了！身體又補充了滿滿的活力！",
                "咕嚕咕嚕～稻田被雨露滋潤，你的身體也在發光喔！",
                "水份補充完畢！你的健康有我守護！",
                "好喝好喝！一步一步朝今天的目標前進囉！"
            ),
            fallbackLinesEn = listOf(
                "Awesome! That's fresh energy for your body!",
                "Slurp slurp! Staying hydrated feels so good!",
                "Hydration logged! Every drop helps you thrive!",
                "Great job! Keep up the healthy habit!"
            )
        ),
        DogVoiceEvent.WATER_GOAL_COMPLETED to VoiceLineSet(
            stringResIds = listOf(
                R.string.voice_water_goal_completed_1,
                R.string.voice_water_goal_completed_2,
                R.string.voice_water_goal_completed_3,
                R.string.voice_water_goal_completed_4
            ),
            fallbackLinesZh = listOf(
                "汪汪汪！今天的飲水目標達成啦！你超級厲害！",
                "慶祝慶祝！稻田金黃燦爛，今天的你元氣滿分！",
                "哇！滿分達標！今晚做個好夢，明天繼續一起加油！",
                "太神啦！今日水分滿載，田園夥伴為你歡呼！"
            ),
            fallbackLinesEn = listOf(
                "Woohoo! Daily water goal completed! You're amazing!",
                "High paws! 100% hydrated today, you did it!",
                "Goal reached! The fields are blooming with your energy!",
                "Fantastic! Pure vitality today, sleep tight tonight!"
            )
        ),
        DogVoiceEvent.DOG_UNLOCKED to VoiceLineSet(
            stringResIds = listOf(
                R.string.voice_dog_unlocked_1,
                R.string.voice_dog_unlocked_2,
                R.string.voice_dog_unlocked_3
            ),
            fallbackLinesZh = listOf(
                "汪！歡迎新夥伴來到田野！一起開心地奔跑吧！",
                "新狗狗加入我們囉！稻田變得更加熱鬧了！",
                "你好呀！我是你的新朋友，以後一起喝水打卡吧！"
            ),
            fallbackLinesEn = listOf(
                "Woof! A new companion arrived at our fields! Welcome!",
                "New friend unlocked! The farm is even happier now!",
                "Hello partner! Let's drink fresh water and run together!"
            )
        ),
        DogVoiceEvent.WATER_REMINDER to VoiceLineSet(
            stringResIds = listOf(
                R.string.voice_water_reminder_1,
                R.string.voice_water_reminder_2,
                R.string.voice_water_reminder_3
            ),
            fallbackLinesZh = listOf(
                "汪汪！休息一下，喝口水滋潤喉嚨吧！",
                "田野微風吹來～提醒你該喝杯水補充水分囉！",
                "夥伴！水盆端來啦，快來喝一口清涼的水吧！"
            ),
            fallbackLinesEn = listOf(
                "Woof! Time for a quick water break, take a sip!",
                "Fresh breeze in the field—don't forget your water!",
                "Water bowl is ready! Stay fresh and drink up!"
            )
        ),
        DogVoiceEvent.QUICK_ADD_SUCCESS to VoiceLineSet(
            stringResIds = listOf(
                R.string.voice_quick_add_success_1,
                R.string.voice_quick_add_success_2,
                R.string.voice_quick_add_success_3
            ),
            fallbackLinesZh = listOf(
                "喝得好快呀！一口氣活力滿滿！",
                "快速補水成功！咕嚕咕嚕真痛快！",
                "乾杯！又喝了一大口好水！"
            ),
            fallbackLinesEn = listOf(
                "Quick sip! Refreshed in a flash!",
                "Gulp gulp! Super quick hydration!",
                "Cheers! Another cup of good water in!"
            )
        ),
        DogVoiceEvent.ENCOURAGEMENT to VoiceLineSet(
            stringResIds = listOf(
                R.string.voice_encouragement_1,
                R.string.voice_encouragement_2,
                R.string.voice_encouragement_3,
                R.string.voice_encouragement_4
            ),
            fallbackLinesZh = listOf(
                "慢慢喝，不著急，陪伴你每一天的健康！",
                "稻浪隨風搖擺，我也會一直陪在你身邊喔！",
                "健康就像田裡的稻米，每天一點點累積就會豐收！",
                "只要看見你健康快樂，我就開心得想轉圈圈！"
            ),
            fallbackLinesEn = listOf(
                "Take it easy, one sip at a time, I'm right by your side!",
                "Like green sprouts growing, healthy habits bloom daily!",
                "Staying healthy is fun when we do it together! Woof!",
                "Seeing you happy and hydrated makes my tail wag!"
            )
        )
    )

    /**
     * Resolves a voice line for an event. Prefers Context string resources to respect current locale,
     * falls back to static string list when context is unavailable or string retrieval fails.
     */
    fun resolveVoiceLine(
        context: Context?,
        event: DogVoiceEvent,
        isEnglish: Boolean = Locale.getDefault().language == "en",
        random: Random = Random.Default
    ): String {
        val lineSet = linesMap[event] ?: linesMap.getValue(DogVoiceEvent.DOG_TAP)

        if (context != null && lineSet.stringResIds.isNotEmpty()) {
            val resId = lineSet.stringResIds.random(random)
            try {
                val str = context.getString(resId)
                if (str.isNotBlank()) return str
            } catch (_: Exception) {
                // fall through to static fallback
            }
        }

        val fallbackList = if (isEnglish) lineSet.fallbackLinesEn else lineSet.fallbackLinesZh
        return fallbackList.random(random)
    }

    /**
     * Returns all fallback lines for testing and verification without Android framework context.
     */
    fun getFallbackLines(event: DogVoiceEvent, isEnglish: Boolean): List<String> {
        val set = linesMap[event] ?: return emptyList()
        return if (isEnglish) set.fallbackLinesEn else set.fallbackLinesZh
    }

    /**
     * Returns the string resource IDs for an event.
     */
    fun getStringResIds(event: DogVoiceEvent): List<Int> {
        return linesMap[event]?.stringResIds ?: emptyList()
    }
}
