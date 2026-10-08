package com.andy.fielddogwater.ui.components

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.andy.fielddogwater.domain.model.DogRarity
import com.andy.fielddogwater.ui.theme.AppTheme
import androidx.compose.ui.res.stringResource
import com.andy.fielddogwater.R
import com.andy.fielddogwater.ui.i18n.CatalogStrings

/**
 * Port of iOS `Views/Components/PremiumBadge.swift`.
 *
 * iOS draws `Image(systemName: "crown.fill")` at 9pt bold + "PRO" at 10pt heavy
 * inside a Capsule filled with the premium gradient. The crown is redrawn as a
 * vector path — no emoji, matching the iOS icon.
 */
@Composable
fun PremiumBadge(
    modifier: Modifier = Modifier
) {
    Box(
        modifier = modifier
            .shadow(
                elevation = 3.dp,
                shape = CircleShape,
                ambientColor = Color(0xFFD98C26).copy(alpha = 0.3f),
                spotColor = Color(0xFFD98C26).copy(alpha = 0.3f)
            )
            .clip(CircleShape)
            .background(AppTheme.premiumGradient)
            .padding(horizontal = 7.dp, vertical = 3.dp),
        contentAlignment = Alignment.Center
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            CrownIcon(modifier = Modifier.size(width = 9.dp, height = 8.dp))
            Spacer(modifier = Modifier.width(3.dp))
            Text(
                text = "PRO",
                color = Color.White,
                fontSize = 10.sp,
                fontWeight = FontWeight.Black
            )
        }
    }
}

/** Vector replacement for the iOS `crown.fill` SF Symbol. */
@Composable
fun CrownIcon(modifier: Modifier = Modifier, color: Color = Color.White) {
    Canvas(modifier = modifier) {
        val w = size.width
        val h = size.height
        val path = Path().apply {
            moveTo(0f, h)
            lineTo(0f, h * 0.30f)
            lineTo(w * 0.25f, h * 0.62f)
            lineTo(w * 0.50f, h * 0.05f)
            lineTo(w * 0.75f, h * 0.62f)
            lineTo(w, h * 0.30f)
            lineTo(w, h)
            close()
        }
        drawPath(path, color)
        drawCircle(
            color = color,
            radius = w * 0.10f,
            center = Offset(w, h * 0.14f)
        )
        drawCircle(
            color = color,
            radius = w * 0.10f,
            center = Offset(0f, h * 0.14f)
        )
    }
}

@Composable
fun RarityTagView(
    rarity: DogRarity,
    modifier: Modifier = Modifier
) {
    val badgeColor = when (rarity) {
        DogRarity.COMMON -> AppTheme.paddyGreen
        DogRarity.RARE -> AppTheme.waterBlue
        DogRarity.EPIC -> Color(0xFF8E44AD)
        DogRarity.LEGENDARY -> AppTheme.riceGold
    }
    val shape = RoundedCornerShape(AppTheme.badgeRadius)

    Box(
        modifier = modifier
            .clip(shape)
            .background(badgeColor.copy(alpha = 0.15f))
            .padding(horizontal = 7.dp, vertical = 3.dp),
        contentAlignment = Alignment.Center
    ) {
        Text(
            text = stringResource(CatalogStrings.dogRarityTitleRes(rarity)),
            color = badgeColor,
            fontSize = 11.sp,
            fontWeight = FontWeight.SemiBold
        )
    }
}
