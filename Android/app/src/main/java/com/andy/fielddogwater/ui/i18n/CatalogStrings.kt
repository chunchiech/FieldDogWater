package com.andy.fielddogwater.ui.i18n

import androidx.annotation.StringRes
import com.andy.fielddogwater.R
import com.andy.fielddogwater.domain.model.ActivityLevel
import com.andy.fielddogwater.domain.model.DogCoatColor
import com.andy.fielddogwater.domain.model.DogEarType
import com.andy.fielddogwater.domain.model.DogMood
import com.andy.fielddogwater.domain.model.DogRarity
import com.andy.fielddogwater.domain.model.FieldStage
import com.andy.fielddogwater.domain.model.FieldTheme

/**
 * Maps catalog ids / enum values to localised string resources.
 *
 * All user-visible catalog copy lives in `res/values/strings.xml` (zh-TW, the
 * default locale) and `res/values-en/strings.xml` (English), so Android picks
 * the right language from the device/app locale. No display text is built in
 * Kotlin any more. Catalogs themselves (ids, unlock rules, coefficients,
 * colour values) are untouched.
 */
object CatalogStrings {

@StringRes
fun dogNameRes(id: String): Int = when (id) {
    "dog_yellow" -> R.string.dog_name_dog_yellow
    "dog_black" -> R.string.dog_name_dog_black
    "dog_white" -> R.string.dog_name_dog_white
    "dog_spotted" -> R.string.dog_name_dog_spotted
    "dog_yellow_white" -> R.string.dog_name_dog_yellow_white
    "dog_black_back" -> R.string.dog_name_dog_black_back
    "dog_corgi_miniature" -> R.string.dog_name_dog_corgi_miniature
    "dog_paddy_guardian" -> R.string.dog_name_dog_paddy_guardian
    "dog_mountain_scout" -> R.string.dog_name_dog_mountain_scout
    "dog_bamboo_spirit" -> R.string.dog_name_dog_bamboo_spirit
    "dog_creek_runner" -> R.string.dog_name_dog_creek_runner
    "dog_tea_harvester" -> R.string.dog_name_dog_tea_harvester
    "dog_red_flame" -> R.string.dog_name_dog_red_flame
    "dog_tiger_brave" -> R.string.dog_name_dog_tiger_brave
    "dog_silver_wolf" -> R.string.dog_name_dog_silver_wolf
    "dog_golden_luck" -> R.string.dog_name_dog_golden_luck
    "dog_ink_master" -> R.string.dog_name_dog_ink_master
    "dog_farmhouse_bao" -> R.string.dog_name_dog_farmhouse_bao
    "dog_courtyard_guard" -> R.string.dog_name_dog_courtyard_guard
    "dog_orchard_scent" -> R.string.dog_name_dog_orchard_scent
    "dog_grain_pile" -> R.string.dog_name_dog_grain_pile
    "dog_morning_bark" -> R.string.dog_name_dog_morning_bark
    "dog_sunset_path" -> R.string.dog_name_dog_sunset_path
    "dog_firewood_cozy" -> R.string.dog_name_dog_firewood_cozy
    "dog_bridge_watcher" -> R.string.dog_name_dog_bridge_watcher
    "dog_lotus_sniff" -> R.string.dog_name_dog_lotus_sniff
    "dog_terrace_hero" -> R.string.dog_name_dog_terrace_hero
    "dog_spring_sprout" -> R.string.dog_name_dog_spring_sprout
    "dog_summer_cicada" -> R.string.dog_name_dog_summer_cicada
    "dog_autumn_grain" -> R.string.dog_name_dog_autumn_grain
    "dog_winter_snow" -> R.string.dog_name_dog_winter_snow
    "dog_rain_water" -> R.string.dog_name_dog_rain_water
    "dog_grain_rain" -> R.string.dog_name_dog_grain_rain
    "dog_summer_breeze" -> R.string.dog_name_dog_summer_breeze
    "dog_autumn_dew" -> R.string.dog_name_dog_autumn_dew
    "dog_frost_fall" -> R.string.dog_name_dog_frost_fall
    "dog_pure_bright" -> R.string.dog_name_dog_pure_bright
    "dog_er_hei" -> R.string.dog_name_dog_er_hei
    "dog_da_zhuang" -> R.string.dog_name_dog_da_zhuang
    "dog_pi_dan" -> R.string.dog_name_dog_pi_dan
    "dog_san_mao" -> R.string.dog_name_dog_san_mao
    "dog_dou_dou" -> R.string.dog_name_dog_dou_dou
    "dog_cui_hua" -> R.string.dog_name_dog_cui_hua
    "dog_tie_dan" -> R.string.dog_name_dog_tie_dan
    "dog_huan_huan" -> R.string.dog_name_dog_huan_huan
    "dog_le_le" -> R.string.dog_name_dog_le_le
    "dog_bao_zi" -> R.string.dog_name_dog_bao_zi
    "dog_xian_tian" -> R.string.dog_name_dog_xian_tian
    "dog_nine_ear" -> R.string.dog_name_dog_nine_ear
    "dog_liang_zhou" -> R.string.dog_name_dog_liang_zhou
    "dog_bashan_hound" -> R.string.dog_name_dog_bashan_hound
    "dog_guangxi_hound" -> R.string.dog_name_dog_guangxi_hound
    "dog_shaanxi_fine" -> R.string.dog_name_dog_shaanxi_fine
    "dog_shandong_fine" -> R.string.dog_name_dog_shandong_fine
    "dog_hunan_wolf" -> R.string.dog_name_dog_hunan_wolf
    "dog_tengchong_snow" -> R.string.dog_name_dog_tengchong_snow
    "dog_guizhou_flower" -> R.string.dog_name_dog_guizhou_flower
    "dog_rural_1" -> R.string.dog_name_dog_rural_1
    "dog_rural_2" -> R.string.dog_name_dog_rural_2
    "dog_rural_3" -> R.string.dog_name_dog_rural_3
    "dog_rural_4" -> R.string.dog_name_dog_rural_4
    "dog_rural_5" -> R.string.dog_name_dog_rural_5
    "dog_rural_6" -> R.string.dog_name_dog_rural_6
    "dog_rural_7" -> R.string.dog_name_dog_rural_7
    "dog_rural_8" -> R.string.dog_name_dog_rural_8
    "dog_rural_9" -> R.string.dog_name_dog_rural_9
    "dog_rural_10" -> R.string.dog_name_dog_rural_10
    "dog_rural_11" -> R.string.dog_name_dog_rural_11
    "dog_rural_12" -> R.string.dog_name_dog_rural_12
    "dog_rural_13" -> R.string.dog_name_dog_rural_13
    "dog_rural_14" -> R.string.dog_name_dog_rural_14
    "dog_rural_15" -> R.string.dog_name_dog_rural_15
    "dog_rural_16" -> R.string.dog_name_dog_rural_16
    "dog_rural_17" -> R.string.dog_name_dog_rural_17
    "dog_rural_18" -> R.string.dog_name_dog_rural_18
    "dog_rural_19" -> R.string.dog_name_dog_rural_19
    "dog_rural_20" -> R.string.dog_name_dog_rural_20
    "dog_rural_21" -> R.string.dog_name_dog_rural_21
    "dog_rural_22" -> R.string.dog_name_dog_rural_22
    "dog_rural_23" -> R.string.dog_name_dog_rural_23
    "dog_rural_24" -> R.string.dog_name_dog_rural_24
    "dog_rural_25" -> R.string.dog_name_dog_rural_25
    "dog_rural_26" -> R.string.dog_name_dog_rural_26
    "dog_rural_27" -> R.string.dog_name_dog_rural_27
    "dog_rural_28" -> R.string.dog_name_dog_rural_28
    "dog_rural_29" -> R.string.dog_name_dog_rural_29
    "dog_rural_30" -> R.string.dog_name_dog_rural_30
    "dog_rural_31" -> R.string.dog_name_dog_rural_31
    "dog_rural_32" -> R.string.dog_name_dog_rural_32
    "dog_rural_33" -> R.string.dog_name_dog_rural_33
    "dog_rural_34" -> R.string.dog_name_dog_rural_34
    "dog_rural_35" -> R.string.dog_name_dog_rural_35
    "dog_rural_36" -> R.string.dog_name_dog_rural_36
    "dog_rural_37" -> R.string.dog_name_dog_rural_37
    "dog_rural_38" -> R.string.dog_name_dog_rural_38
    "dog_rural_39" -> R.string.dog_name_dog_rural_39
    "dog_rural_40" -> R.string.dog_name_dog_rural_40
    "dog_rural_41" -> R.string.dog_name_dog_rural_41
    "dog_rural_42" -> R.string.dog_name_dog_rural_42
    "dog_rural_43" -> R.string.dog_name_dog_rural_43
    "dog_rural_44" -> R.string.dog_name_dog_rural_44
    "dog_rural_45" -> R.string.dog_name_dog_rural_45
    "dog_rural_46" -> R.string.dog_name_dog_rural_46
    "dog_rural_47" -> R.string.dog_name_dog_rural_47
    "dog_rural_48" -> R.string.dog_name_dog_rural_48
    else -> R.string.dog_name_dog_yellow
}

@StringRes
fun dogDescRes(id: String): Int = when (id) {
    "dog_yellow" -> R.string.dog_desc_dog_yellow
    "dog_black" -> R.string.dog_desc_dog_black
    "dog_white" -> R.string.dog_desc_dog_white
    "dog_spotted" -> R.string.dog_desc_dog_spotted
    "dog_yellow_white" -> R.string.dog_desc_dog_yellow_white
    "dog_black_back" -> R.string.dog_desc_dog_black_back
    "dog_corgi_miniature" -> R.string.dog_desc_dog_corgi_miniature
    "dog_paddy_guardian" -> R.string.dog_desc_dog_paddy_guardian
    "dog_mountain_scout" -> R.string.dog_desc_dog_mountain_scout
    "dog_bamboo_spirit" -> R.string.dog_desc_dog_bamboo_spirit
    "dog_creek_runner" -> R.string.dog_desc_dog_creek_runner
    "dog_tea_harvester" -> R.string.dog_desc_dog_tea_harvester
    "dog_red_flame" -> R.string.dog_desc_dog_red_flame
    "dog_tiger_brave" -> R.string.dog_desc_dog_tiger_brave
    "dog_silver_wolf" -> R.string.dog_desc_dog_silver_wolf
    "dog_golden_luck" -> R.string.dog_desc_dog_golden_luck
    "dog_ink_master" -> R.string.dog_desc_dog_ink_master
    "dog_farmhouse_bao" -> R.string.dog_desc_dog_farmhouse_bao
    "dog_courtyard_guard" -> R.string.dog_desc_dog_courtyard_guard
    "dog_orchard_scent" -> R.string.dog_desc_dog_orchard_scent
    "dog_grain_pile" -> R.string.dog_desc_dog_grain_pile
    "dog_morning_bark" -> R.string.dog_desc_dog_morning_bark
    "dog_sunset_path" -> R.string.dog_desc_dog_sunset_path
    "dog_firewood_cozy" -> R.string.dog_desc_dog_firewood_cozy
    "dog_bridge_watcher" -> R.string.dog_desc_dog_bridge_watcher
    "dog_lotus_sniff" -> R.string.dog_desc_dog_lotus_sniff
    "dog_terrace_hero" -> R.string.dog_desc_dog_terrace_hero
    "dog_spring_sprout" -> R.string.dog_desc_dog_spring_sprout
    "dog_summer_cicada" -> R.string.dog_desc_dog_summer_cicada
    "dog_autumn_grain" -> R.string.dog_desc_dog_autumn_grain
    "dog_winter_snow" -> R.string.dog_desc_dog_winter_snow
    "dog_rain_water" -> R.string.dog_desc_dog_rain_water
    "dog_grain_rain" -> R.string.dog_desc_dog_grain_rain
    "dog_summer_breeze" -> R.string.dog_desc_dog_summer_breeze
    "dog_autumn_dew" -> R.string.dog_desc_dog_autumn_dew
    "dog_frost_fall" -> R.string.dog_desc_dog_frost_fall
    "dog_pure_bright" -> R.string.dog_desc_dog_pure_bright
    "dog_er_hei" -> R.string.dog_desc_dog_er_hei
    "dog_da_zhuang" -> R.string.dog_desc_dog_da_zhuang
    "dog_pi_dan" -> R.string.dog_desc_dog_pi_dan
    "dog_san_mao" -> R.string.dog_desc_dog_san_mao
    "dog_dou_dou" -> R.string.dog_desc_dog_dou_dou
    "dog_cui_hua" -> R.string.dog_desc_dog_cui_hua
    "dog_tie_dan" -> R.string.dog_desc_dog_tie_dan
    "dog_huan_huan" -> R.string.dog_desc_dog_huan_huan
    "dog_le_le" -> R.string.dog_desc_dog_le_le
    "dog_bao_zi" -> R.string.dog_desc_dog_bao_zi
    "dog_xian_tian" -> R.string.dog_desc_dog_xian_tian
    "dog_nine_ear" -> R.string.dog_desc_dog_nine_ear
    "dog_liang_zhou" -> R.string.dog_desc_dog_liang_zhou
    "dog_bashan_hound" -> R.string.dog_desc_dog_bashan_hound
    "dog_guangxi_hound" -> R.string.dog_desc_dog_guangxi_hound
    "dog_shaanxi_fine" -> R.string.dog_desc_dog_shaanxi_fine
    "dog_shandong_fine" -> R.string.dog_desc_dog_shandong_fine
    "dog_hunan_wolf" -> R.string.dog_desc_dog_hunan_wolf
    "dog_tengchong_snow" -> R.string.dog_desc_dog_tengchong_snow
    "dog_guizhou_flower" -> R.string.dog_desc_dog_guizhou_flower
    "rural" -> R.string.dog_desc_rural
    "dog_rural_1" -> R.string.dog_desc_dog_rural_1
    "dog_rural_2" -> R.string.dog_desc_dog_rural_2
    "dog_rural_3" -> R.string.dog_desc_dog_rural_3
    "dog_rural_4" -> R.string.dog_desc_dog_rural_4
    "dog_rural_5" -> R.string.dog_desc_dog_rural_5
    "dog_rural_6" -> R.string.dog_desc_dog_rural_6
    "dog_rural_7" -> R.string.dog_desc_dog_rural_7
    "dog_rural_8" -> R.string.dog_desc_dog_rural_8
    "dog_rural_9" -> R.string.dog_desc_dog_rural_9
    "dog_rural_10" -> R.string.dog_desc_dog_rural_10
    "dog_rural_11" -> R.string.dog_desc_dog_rural_11
    "dog_rural_12" -> R.string.dog_desc_dog_rural_12
    "dog_rural_13" -> R.string.dog_desc_dog_rural_13
    "dog_rural_14" -> R.string.dog_desc_dog_rural_14
    "dog_rural_15" -> R.string.dog_desc_dog_rural_15
    "dog_rural_16" -> R.string.dog_desc_dog_rural_16
    "dog_rural_17" -> R.string.dog_desc_dog_rural_17
    "dog_rural_18" -> R.string.dog_desc_dog_rural_18
    "dog_rural_19" -> R.string.dog_desc_dog_rural_19
    "dog_rural_20" -> R.string.dog_desc_dog_rural_20
    "dog_rural_21" -> R.string.dog_desc_dog_rural_21
    "dog_rural_22" -> R.string.dog_desc_dog_rural_22
    "dog_rural_23" -> R.string.dog_desc_dog_rural_23
    "dog_rural_24" -> R.string.dog_desc_dog_rural_24
    "dog_rural_25" -> R.string.dog_desc_dog_rural_25
    "dog_rural_26" -> R.string.dog_desc_dog_rural_26
    "dog_rural_27" -> R.string.dog_desc_dog_rural_27
    "dog_rural_28" -> R.string.dog_desc_dog_rural_28
    "dog_rural_29" -> R.string.dog_desc_dog_rural_29
    "dog_rural_30" -> R.string.dog_desc_dog_rural_30
    "dog_rural_31" -> R.string.dog_desc_dog_rural_31
    "dog_rural_32" -> R.string.dog_desc_dog_rural_32
    "dog_rural_33" -> R.string.dog_desc_dog_rural_33
    "dog_rural_34" -> R.string.dog_desc_dog_rural_34
    "dog_rural_35" -> R.string.dog_desc_dog_rural_35
    "dog_rural_36" -> R.string.dog_desc_dog_rural_36
    "dog_rural_37" -> R.string.dog_desc_dog_rural_37
    "dog_rural_38" -> R.string.dog_desc_dog_rural_38
    "dog_rural_39" -> R.string.dog_desc_dog_rural_39
    "dog_rural_40" -> R.string.dog_desc_dog_rural_40
    "dog_rural_41" -> R.string.dog_desc_dog_rural_41
    "dog_rural_42" -> R.string.dog_desc_dog_rural_42
    "dog_rural_43" -> R.string.dog_desc_dog_rural_43
    "dog_rural_44" -> R.string.dog_desc_dog_rural_44
    "dog_rural_45" -> R.string.dog_desc_dog_rural_45
    "dog_rural_46" -> R.string.dog_desc_dog_rural_46
    "dog_rural_47" -> R.string.dog_desc_dog_rural_47
    "dog_rural_48" -> R.string.dog_desc_dog_rural_48
    else -> R.string.dog_desc_dog_yellow
}

@StringRes
fun dogFeatureRes(id: String): Int = when (id) {
    "dog_yellow" -> R.string.dog_feat_dog_yellow
    "dog_black" -> R.string.dog_feat_dog_black
    "dog_white" -> R.string.dog_feat_dog_white
    "dog_spotted" -> R.string.dog_feat_dog_spotted
    "dog_yellow_white" -> R.string.dog_feat_dog_yellow_white
    "dog_black_back" -> R.string.dog_feat_dog_black_back
    "dog_paddy_guardian" -> R.string.dog_feat_dog_paddy_guardian
    "dog_creek_runner" -> R.string.dog_feat_dog_creek_runner
    "dog_farmhouse_bao" -> R.string.dog_feat_dog_farmhouse_bao
    "dog_courtyard_guard" -> R.string.dog_feat_dog_courtyard_guard
    "dog_grain_pile" -> R.string.dog_feat_dog_grain_pile
    "dog_morning_bark" -> R.string.dog_feat_dog_morning_bark
    "dog_er_hei" -> R.string.dog_feat_dog_er_hei
    "dog_da_zhuang" -> R.string.dog_feat_dog_da_zhuang
    "dog_pi_dan" -> R.string.dog_feat_dog_pi_dan
    "dog_san_mao" -> R.string.dog_feat_dog_san_mao
    "dog_dou_dou" -> R.string.dog_feat_dog_dou_dou
    "dog_tie_dan" -> R.string.dog_feat_dog_tie_dan
    "dog_huan_huan" -> R.string.dog_feat_dog_huan_huan
    "dog_le_le" -> R.string.dog_feat_dog_le_le
    "dog_bao_zi" -> R.string.dog_feat_dog_bao_zi
    "dog_corgi_miniature" -> R.string.dog_feat_dog_corgi_miniature
    "default" -> R.string.dog_feat_default
    else -> R.string.dog_feat_default
}

@StringRes
fun fieldNameRes(id: String): Int = when (id) {
    "field_morning_paddy" -> R.string.field_name_field_morning_paddy
    "field_golden_wheat" -> R.string.field_name_field_golden_wheat
    "field_mountain_tea" -> R.string.field_name_field_mountain_tea
    "field_clear_creek" -> R.string.field_name_field_clear_creek
    "field_sunflower" -> R.string.field_name_field_sunflower
    "field_lotus_pond" -> R.string.field_name_field_lotus_pond
    "field_bamboo_path" -> R.string.field_name_field_bamboo_path
    "field_terrace_clouds" -> R.string.field_name_field_terrace_clouds
    "field_autumn_orchard" -> R.string.field_name_field_autumn_orchard
    "field_countryside_warm" -> R.string.field_name_field_countryside_warm
    "field_sunset_fishing" -> R.string.field_name_field_sunset_fishing
    "field_maple_grove" -> R.string.field_name_field_maple_grove
    "field_lavender_dream" -> R.string.field_name_field_lavender_dream
    "field_sakura_blossom" -> R.string.field_name_field_sakura_blossom
    "field_reed_wetlands" -> R.string.field_name_field_reed_wetlands
    "field_starry_night" -> R.string.field_name_field_starry_night
    "field_spring_orchard" -> R.string.field_name_field_spring_orchard
    "field_desert_spring" -> R.string.field_name_field_desert_spring
    "field_winter_snow" -> R.string.field_name_field_winter_snow
    "field_ancient_moss" -> R.string.field_name_field_ancient_moss
    "field_blooming_farm" -> R.string.field_name_field_blooming_farm
    else -> R.string.field_name_field_morning_paddy
}

@StringRes
fun fieldDescRes(id: String): Int = when (id) {
    "field_morning_paddy" -> R.string.field_desc_field_morning_paddy
    "field_golden_wheat" -> R.string.field_desc_field_golden_wheat
    "field_mountain_tea" -> R.string.field_desc_field_mountain_tea
    "field_clear_creek" -> R.string.field_desc_field_clear_creek
    "field_sunflower" -> R.string.field_desc_field_sunflower
    "field_lotus_pond" -> R.string.field_desc_field_lotus_pond
    "field_bamboo_path" -> R.string.field_desc_field_bamboo_path
    "field_terrace_clouds" -> R.string.field_desc_field_terrace_clouds
    "field_autumn_orchard" -> R.string.field_desc_field_autumn_orchard
    "field_countryside_warm" -> R.string.field_desc_field_countryside_warm
    "field_sunset_fishing" -> R.string.field_desc_field_sunset_fishing
    "field_maple_grove" -> R.string.field_desc_field_maple_grove
    "field_lavender_dream" -> R.string.field_desc_field_lavender_dream
    "field_sakura_blossom" -> R.string.field_desc_field_sakura_blossom
    "field_reed_wetlands" -> R.string.field_desc_field_reed_wetlands
    "field_starry_night" -> R.string.field_desc_field_starry_night
    "field_spring_orchard" -> R.string.field_desc_field_spring_orchard
    "field_desert_spring" -> R.string.field_desc_field_desert_spring
    "field_winter_snow" -> R.string.field_desc_field_winter_snow
    "field_ancient_moss" -> R.string.field_desc_field_ancient_moss
    "field_blooming_farm" -> R.string.field_desc_field_blooming_farm
    else -> R.string.field_desc_field_morning_paddy
}

@StringRes
fun drinkNameRes(id: String): Int = when (id) {
    "water" -> R.string.drink_name_water
    "sparkling_water" -> R.string.drink_name_sparkling_water
    "tea" -> R.string.drink_name_tea
    "coffee" -> R.string.drink_name_coffee
    "milk" -> R.string.drink_name_milk
    "juice" -> R.string.drink_name_juice
    else -> R.string.drink_name_water
}

@StringRes
fun drinkDescRes(id: String): Int = when (id) {
    "water" -> R.string.drink_desc_water
    "sparkling_water" -> R.string.drink_desc_sparkling_water
    "tea" -> R.string.drink_desc_tea
    "coffee" -> R.string.drink_desc_coffee
    "milk" -> R.string.drink_desc_milk
    "juice" -> R.string.drink_desc_juice
    else -> R.string.drink_desc_water
}

@StringRes
fun dogCoatTitleRes(value: DogCoatColor): Int = when (value) {
    DogCoatColor.YELLOW -> R.string.coat_yellow
    DogCoatColor.BLACK -> R.string.coat_black
    DogCoatColor.WHITE -> R.string.coat_white
    DogCoatColor.SPOTTED -> R.string.coat_spotted
    DogCoatColor.YELLOW_WHITE -> R.string.coat_yellowWhite
    DogCoatColor.BLACK_BACK -> R.string.coat_blackBack
    DogCoatColor.RED_BROWN -> R.string.coat_redBrown
    DogCoatColor.GRAY_WOLF -> R.string.coat_grayWolf
    DogCoatColor.CREAM -> R.string.coat_cream
    DogCoatColor.TIGER_STRIPE -> R.string.coat_tigerStripe
}

@StringRes
fun dogEarTitleRes(value: DogEarType): Int = when (value) {
    DogEarType.PRICK -> R.string.ear_prick
    DogEarType.FLOPPY -> R.string.ear_floppy
    DogEarType.SEMI_PRICK -> R.string.ear_semiPrick
    DogEarType.ROUND -> R.string.ear_round
}

@StringRes
fun dogRarityTitleRes(value: DogRarity): Int = when (value) {
    DogRarity.COMMON -> R.string.rarity_common
    DogRarity.RARE -> R.string.rarity_rare
    DogRarity.EPIC -> R.string.rarity_epic
    DogRarity.LEGENDARY -> R.string.rarity_legendary
}

@StringRes
fun activityTitleRes(value: ActivityLevel): Int = when (value) {
    ActivityLevel.SEDENTARY -> R.string.activity_sedentary_title
    ActivityLevel.MODERATE -> R.string.activity_moderate_title
    ActivityLevel.VERY_ACTIVE -> R.string.activity_veryActive_title
}

@StringRes
fun activityDescRes(value: ActivityLevel): Int = when (value) {
    ActivityLevel.SEDENTARY -> R.string.activity_sedentary_desc
    ActivityLevel.MODERATE -> R.string.activity_moderate_desc
    ActivityLevel.VERY_ACTIVE -> R.string.activity_veryActive_desc
}

@StringRes
fun dogMoodDialogueRes(value: DogMood): Int = when (value) {
    DogMood.SLEEPY -> R.string.dog_mood_SLEEPY_dialogue
    DogMood.THIRSTY -> R.string.dog_mood_THIRSTY_dialogue
    DogMood.WAKING_UP -> R.string.dog_mood_WAKING_UP_dialogue
    DogMood.PLAYFUL -> R.string.dog_mood_PLAYFUL_dialogue
    DogMood.CHEERFUL -> R.string.dog_mood_CHEERFUL_dialogue
    DogMood.EXCITED -> R.string.dog_mood_EXCITED_dialogue
    DogMood.FULLY_HYDRATED -> R.string.dog_mood_FULLY_HYDRATED_dialogue
}

@StringRes
fun stageTitleRes(value: FieldStage): Int = when (value) {
    FieldStage.WASTELAND -> R.string.stage_WASTELAND
    FieldStage.TINY_SPROUTS -> R.string.stage_TINY_SPROUTS
    FieldStage.GROWING_PLANTS -> R.string.stage_GROWING_PLANTS
    FieldStage.RICE_PADDY -> R.string.stage_RICE_PADDY
    FieldStage.NEAR_COMPLETE -> R.string.stage_NEAR_COMPLETE
    FieldStage.LUSH_PARADISE -> R.string.stage_LUSH_PARADISE
}

@StringRes
fun themeTitleRes(value: FieldTheme): Int = when (value) {
    FieldTheme.PADDY -> R.string.theme_paddy
    FieldTheme.WHEAT -> R.string.theme_wheat
    FieldTheme.TEA -> R.string.theme_tea
    FieldTheme.RIVER -> R.string.theme_river
    FieldTheme.FLOWER -> R.string.theme_flower
    FieldTheme.BAMBOO -> R.string.theme_bamboo
    FieldTheme.ORCHARD -> R.string.theme_orchard
    FieldTheme.TERRACE -> R.string.theme_terrace
}
}
