package com.andy.fielddogwater.ui.theme

import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp

private val LightColorScheme = lightColorScheme(
    primary = PaddyGreen,
    onPrimary = Color.White,
    primaryContainer = WaterLight,
    onPrimaryContainer = WaterDeep,
    secondary = WaterBlue,
    onSecondary = Color.White,
    secondaryContainer = FreshSprout.copy(alpha = 0.2f),
    onSecondaryContainer = PaddyGreen,
    tertiary = RiceGold,
    onTertiary = Color(0xFF3E2723),
    tertiaryContainer = WheatWarm,
    onTertiaryContainer = Color(0xFF4E342E),
    background = BackgroundLight,
    onBackground = Color(0xFF1E211F),
    surface = SurfaceLight,
    onSurface = Color(0xFF1E211F),
    surfaceVariant = SurfaceSubtleLight,
    onSurfaceVariant = Color(0xFF5A625C),
    outline = BorderSubtleLight,
    error = Color(0xFFBA1A1A),
    onError = Color.White
)

private val DarkColorScheme = darkColorScheme(
    primary = FreshSprout,
    onPrimary = Color(0xFF003915),
    primaryContainer = WaterDeep,
    onPrimaryContainer = WaterLight,
    secondary = WaterBlue,
    onSecondary = Color.White,
    secondaryContainer = PaddyGreen.copy(alpha = 0.3f),
    onSecondaryContainer = FreshSprout,
    tertiary = RiceGold,
    onTertiary = Color(0xFF3E2723),
    tertiaryContainer = Color(0xFF543E08),
    onTertiaryContainer = WheatWarm,
    background = BackgroundDark,
    onBackground = Color(0xFFE2E4E1),
    surface = SurfaceDark,
    onSurface = Color(0xFFE2E4E1),
    surfaceVariant = SurfaceSubtleDark,
    onSurfaceVariant = Color(0xFFA1A8A2),
    outline = BorderSubtleDark,
    error = Color(0xFFFFB4AB),
    onError = Color(0xFF690005)
)

/**
 * Global AppTheme object providing design tokens matching iOS AppTheme.
 */
object AppTheme {
    // Brand Naturals
    val paddyGreen: Color get() = PaddyGreen
    val freshSprout: Color get() = FreshSprout
    val riceGold: Color get() = RiceGold
    val wheatWarm: Color get() = WheatWarm

    // Water & Sky
    val waterBlue: Color get() = WaterBlue
    val waterDeep: Color get() = WaterDeep
    val waterLight: Color get() = WaterLight
    val streamCyan: Color get() = StreamCyan

    // Earth & Dog Coats
    val dogYellow: Color get() = DogYellow
    val dogTan: Color get() = DogTan
    val dogBlack: Color get() = DogBlack
    val dogWhite: Color get() = DogWhite
    val earthBrown: Color get() = EarthBrown
    val terracotta: Color get() = Terracotta

    // Gradients
    val waterGradient: Brush get() = WaterGradient
    val paddyGradient: Brush get() = PaddyGradient
    val sunriseGradient: Brush get() = SunriseGradient
    val premiumGradient: Brush get() = PremiumGradient

    // Shapes
    val cardRadius = 22.dp
    val buttonRadius = 16.dp
    val badgeRadius = 10.dp
    val cardShape = RoundedCornerShape(22.dp)
    val buttonShape = RoundedCornerShape(16.dp)
    val badgeShape = RoundedCornerShape(10.dp)
}

@Composable
fun FieldDogWaterTheme(
    darkTheme: Boolean = isSystemInDarkTheme(),
    dynamicColor: Boolean = false, // Forced OFF to preserve brand colors
    content: @Composable () -> Unit
) {
    val colorScheme = if (darkTheme) DarkColorScheme else LightColorScheme

    MaterialTheme(
        colorScheme = colorScheme,
        typography = Typography,
        content = content
    )
}
