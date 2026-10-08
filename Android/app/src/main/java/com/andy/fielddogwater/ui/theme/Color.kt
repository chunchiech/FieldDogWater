package com.andy.fielddogwater.ui.theme

import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color

// Brand Naturals
val PaddyGreen = Color(0xFF389459)
val FreshSprout = Color(0xFF6BBD75)
val RiceGold = Color(0xFFEBBA47)
val WheatWarm = Color(0xFFF5DBA6)

// Water & Sky
val WaterBlue = Color(0xFF3399DB)
val WaterDeep = Color(0xFF1F6BAD)
val WaterLight = Color(0xFFD1EBFA)
val StreamCyan = Color(0xFF40B8C7)

// Earth & Dog Coats
val DogYellow = Color(0xFFE09E47)
val DogTan = Color(0xFFC7853D)
val DogBlack = Color(0xFF2E2E33)
val DogWhite = Color(0xFFF5F2EB)
val EarthBrown = Color(0xFF8C613D)
val Terracotta = Color(0xFFD67352)

// Backgrounds & Surfaces
val BackgroundLight = Color(0xFFF6F8F5)
val BackgroundDark = Color(0xFF121413)
val SurfaceLight = Color(0xFFFFFFFF)
val SurfaceDark = Color(0xFF1E211F)
val SurfaceSubtleLight = Color(0xFFEFF3EE)
val SurfaceSubtleDark = Color(0xFF272B28)
val BorderSubtleLight = Color(0x1F000000)
val BorderSubtleDark = Color(0x2EFFFFFF)

// Gradients
val WaterGradient = Brush.linearGradient(listOf(WaterBlue, StreamCyan))
val PaddyGradient = Brush.linearGradient(listOf(FreshSprout, PaddyGreen))
val SunriseGradient = Brush.linearGradient(listOf(Color(0xFFFFC78C), Color(0xFFFA9973)))
val PremiumGradient = Brush.linearGradient(listOf(Color(0xFFF2BF40), Color(0xFFD98C26)))

// Legacy compatibility aliases
val Green80 = FreshSprout
val GreenGrey80 = WaterLight
val Amber80 = WheatWarm
val Green40 = PaddyGreen
val GreenGrey40 = StreamCyan
val Amber40 = RiceGold
