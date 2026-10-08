package com.andy.fielddogwater.catalog

import android.content.Context
import com.andy.fielddogwater.domain.model.FieldScene
import com.andy.fielddogwater.domain.model.FieldTheme

/**
 * Mirrors iOS `Models/FieldCatalog.swift` verbatim: same ids, same order,
 * same names/descriptions and the same sky/ground colours.
 *
 * 21 scenes = 2 free (unlockedByDefault) + 19 PRO (premiumRequired).
 *
 * Display names/descriptions are resolved from string resources at runtime so
 * they localise properly for the current device/app locale.
 */
object FieldCatalog {
    private var cachedFields: List<FieldScene>? = null
    private var cachedDefaultField: FieldScene? = null
    private var cachedGoldenWheatField: FieldScene? = null

    fun getAllFields(context: Context): List<FieldScene> {
        if (cachedFields == null) {
            cachedFields = buildAllFields(context)
        }
        return cachedFields!!
    }

    fun getDefaultField(context: Context): FieldScene {
        if (cachedDefaultField == null) {
            val fields = getAllFields(context)
            cachedDefaultField = fields.first()
        }
        return cachedDefaultField!!
    }

    fun getGoldenWheatField(context: Context): FieldScene {
        if (cachedGoldenWheatField == null) {
            val fields = getAllFields(context)
            cachedGoldenWheatField = fields[1]
        }
        return cachedGoldenWheatField!!
    }

    fun getFreeFields(context: Context): List<FieldScene> = listOf(
        getDefaultField(context),
        getGoldenWheatField(context)
    )

    private fun buildAllFields(context: Context): List<FieldScene> {
        val res = context.resources

        val defaultField = FieldScene(
            id = "field_morning_paddy",
            name = res.getString(com.andy.fielddogwater.R.string.field_name_field_morning_paddy),
            englishName = "Morning Paddy Field",
            description = res.getString(com.andy.fielddogwater.R.string.field_desc_field_morning_paddy),
            theme = FieldTheme.PADDY,
            skyColorHex = "#81D4FA",
            groundColorHex = "#43A047",
            premiumRequired = false,
            unlockedByDefault = true
        )

        val goldenWheatField = FieldScene(
            id = "field_golden_wheat",
            name = res.getString(com.andy.fielddogwater.R.string.field_name_field_golden_wheat),
            englishName = "Golden Wheat Field",
            description = res.getString(com.andy.fielddogwater.R.string.field_desc_field_golden_wheat),
            theme = FieldTheme.WHEAT,
            skyColorHex = "#FFCC80",
            groundColorHex = "#F9A825",
            premiumRequired = false,
            unlockedByDefault = true
        )

        return listOf(
            defaultField,
            goldenWheatField,
            FieldScene(
                id = "field_mountain_tea",
                name = res.getString(com.andy.fielddogwater.R.string.field_name_field_mountain_tea),
                englishName = "Cloud Tea Plantation",
                description = res.getString(com.andy.fielddogwater.R.string.field_desc_field_mountain_tea),
                theme = FieldTheme.TEA,
                skyColorHex = "#B0BEC5",
                groundColorHex = "#2E7D32",
                premiumRequired = true
            ),
            FieldScene(
                id = "field_clear_creek",
                name = res.getString(com.andy.fielddogwater.R.string.field_name_field_clear_creek),
                englishName = "Clear Creek Oasis",
                description = res.getString(com.andy.fielddogwater.R.string.field_desc_field_clear_creek),
                theme = FieldTheme.RIVER,
                skyColorHex = "#80DEEA",
                groundColorHex = "#00897B",
                premiumRequired = true
            ),
            FieldScene(
                id = "field_sunflower",
                name = res.getString(com.andy.fielddogwater.R.string.field_name_field_sunflower),
                englishName = "Sunflower Sea",
                description = res.getString(com.andy.fielddogwater.R.string.field_desc_field_sunflower),
                theme = FieldTheme.FLOWER,
                skyColorHex = "#FFE082",
                groundColorHex = "#FBC02D",
                premiumRequired = true
            ),
            FieldScene(
                id = "field_lotus_pond",
                name = res.getString(com.andy.fielddogwater.R.string.field_name_field_lotus_pond),
                englishName = "Lotus Pond Haven",
                description = res.getString(com.andy.fielddogwater.R.string.field_desc_field_lotus_pond),
                theme = FieldTheme.RIVER,
                skyColorHex = "#B2EBF2",
                groundColorHex = "#00ACC1",
                premiumRequired = true
            ),
            FieldScene(
                id = "field_bamboo_path",
                name = res.getString(com.andy.fielddogwater.R.string.field_name_field_bamboo_path),
                englishName = "Bamboo Sanctuary",
                description = res.getString(com.andy.fielddogwater.R.string.field_desc_field_bamboo_path),
                theme = FieldTheme.BAMBOO,
                skyColorHex = "#C8E6C9",
                groundColorHex = "#388E3C",
                premiumRequired = true
            ),
            FieldScene(
                id = "field_terrace_clouds",
                name = res.getString(com.andy.fielddogwater.R.string.field_name_field_terrace_clouds),
                englishName = "Dragon Spine Terraces",
                description = res.getString(com.andy.fielddogwater.R.string.field_desc_field_terrace_clouds),
                theme = FieldTheme.TERRACE,
                skyColorHex = "#90CAF9",
                groundColorHex = "#558B2F",
                premiumRequired = true
            ),
            FieldScene(
                id = "field_autumn_orchard",
                name = res.getString(com.andy.fielddogwater.R.string.field_name_field_autumn_orchard),
                englishName = "Autumn Orchard",
                description = res.getString(com.andy.fielddogwater.R.string.field_desc_field_autumn_orchard),
                theme = FieldTheme.ORCHARD,
                skyColorHex = "#FFAB91",
                groundColorHex = "#D84315",
                premiumRequired = true
            ),
            FieldScene(
                id = "field_countryside_warm",
                name = res.getString(com.andy.fielddogwater.R.string.field_name_field_countryside_warm),
                englishName = "Sunny Farmstead",
                description = res.getString(com.andy.fielddogwater.R.string.field_desc_field_countryside_warm),
                theme = FieldTheme.PADDY,
                skyColorHex = "#FFE082",
                groundColorHex = "#689F38",
                premiumRequired = true
            ),
            FieldScene(
                id = "field_sunset_fishing",
                name = res.getString(com.andy.fielddogwater.R.string.field_name_field_sunset_fishing),
                englishName = "Sunset Fishing Cove",
                description = res.getString(com.andy.fielddogwater.R.string.field_desc_field_sunset_fishing),
                theme = FieldTheme.RIVER,
                skyColorHex = "#FF8A65",
                groundColorHex = "#0277BD",
                premiumRequired = true
            ),
            FieldScene(
                id = "field_maple_grove",
                name = res.getString(com.andy.fielddogwater.R.string.field_name_field_maple_grove),
                englishName = "Maple Grove Twilight",
                description = res.getString(com.andy.fielddogwater.R.string.field_desc_field_maple_grove),
                theme = FieldTheme.ORCHARD,
                skyColorHex = "#FFCCBC",
                groundColorHex = "#BF360C",
                premiumRequired = true
            ),
            FieldScene(
                id = "field_lavender_dream",
                name = res.getString(com.andy.fielddogwater.R.string.field_name_field_lavender_dream),
                englishName = "Lavender Dreamland",
                description = res.getString(com.andy.fielddogwater.R.string.field_desc_field_lavender_dream),
                theme = FieldTheme.FLOWER,
                skyColorHex = "#D1C4E9",
                groundColorHex = "#7E57C2",
                premiumRequired = true
            ),
            FieldScene(
                id = "field_sakura_blossom",
                name = res.getString(com.andy.fielddogwater.R.string.field_name_field_sakura_blossom),
                englishName = "Cherry Blossom Valley",
                description = res.getString(com.andy.fielddogwater.R.string.field_desc_field_sakura_blossom),
                theme = FieldTheme.FLOWER,
                skyColorHex = "#F8BBD0",
                groundColorHex = "#EC407A",
                premiumRequired = true
            ),
            FieldScene(
                id = "field_reed_wetlands",
                name = res.getString(com.andy.fielddogwater.R.string.field_name_field_reed_wetlands),
                englishName = "Reed Wetlands",
                description = res.getString(com.andy.fielddogwater.R.string.field_desc_field_reed_wetlands),
                theme = FieldTheme.RIVER,
                skyColorHex = "#CFD8DC",
                groundColorHex = "#546E7A",
                premiumRequired = true
            ),
            FieldScene(
                id = "field_starry_night",
                name = res.getString(com.andy.fielddogwater.R.string.field_name_field_starry_night),
                englishName = "Starry Night Fields",
                description = res.getString(com.andy.fielddogwater.R.string.field_desc_field_starry_night),
                theme = FieldTheme.TERRACE,
                skyColorHex = "#1A237E",
                groundColorHex = "#283593",
                premiumRequired = true
            ),
            FieldScene(
                id = "field_spring_orchard",
                name = res.getString(com.andy.fielddogwater.R.string.field_name_field_spring_orchard),
                englishName = "Pear Blossom Orchard",
                description = res.getString(com.andy.fielddogwater.R.string.field_desc_field_spring_orchard),
                theme = FieldTheme.ORCHARD,
                skyColorHex = "#E1F5FE",
                groundColorHex = "#81C784",
                premiumRequired = true
            ),
            FieldScene(
                id = "field_desert_spring",
                name = res.getString(com.andy.fielddogwater.R.string.field_name_field_desert_spring),
                englishName = "Crescent Oasis",
                description = res.getString(com.andy.fielddogwater.R.string.field_desc_field_desert_spring),
                theme = FieldTheme.RIVER,
                skyColorHex = "#FFE082",
                groundColorHex = "#00838F",
                premiumRequired = true
            ),
            FieldScene(
                id = "field_winter_snow",
                name = res.getString(com.andy.fielddogwater.R.string.field_name_field_winter_snow),
                englishName = "Winter Wonderland",
                description = res.getString(com.andy.fielddogwater.R.string.field_desc_field_winter_snow),
                theme = FieldTheme.PADDY,
                skyColorHex = "#E0F7FA",
                groundColorHex = "#90A4AE",
                premiumRequired = true
            ),
            FieldScene(
                id = "field_ancient_moss",
                name = res.getString(com.andy.fielddogwater.R.string.field_name_field_ancient_moss),
                englishName = "Ancient Moss Valley",
                description = res.getString(com.andy.fielddogwater.R.string.field_desc_field_ancient_moss),
                theme = FieldTheme.BAMBOO,
                skyColorHex = "#DCEDC8",
                groundColorHex = "#33691E",
                premiumRequired = true
            ),
            FieldScene(
                id = "field_blooming_farm",
                name = res.getString(com.andy.fielddogwater.R.string.field_name_field_blooming_farm),
                englishName = "Blooming Cottage",
                description = res.getString(com.andy.fielddogwater.R.string.field_desc_field_blooming_farm),
                theme = FieldTheme.FLOWER,
                skyColorHex = "#FFF9C4",
                groundColorHex = "#43A047",
                premiumRequired = true
            )
        )
    }

    fun field(context: Context, id: String?): FieldScene =
        getAllFields(context).firstOrNull { it.id == id } ?: getDefaultField(context)
}
