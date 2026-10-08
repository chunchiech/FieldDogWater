package com.andy.fielddogwater.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.BubbleChart
import androidx.compose.material.icons.filled.Eco
import androidx.compose.material.icons.filled.LocalCafe
import androidx.compose.material.icons.filled.LocalDrink
import androidx.compose.material.icons.filled.WaterDrop
import androidx.compose.material.icons.filled.WineBar
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.andy.fielddogwater.domain.model.DrinkItem
import com.andy.fielddogwater.ui.theme.AppTheme
import com.andy.fielddogwater.ui.i18n.CatalogStrings
import androidx.compose.ui.res.stringResource
import com.andy.fielddogwater.R

/**
 * Port of iOS `Views/Home/HomeView.swift` -> `drinkSelectorBar`.
 *
 * iOS: horizontal ScrollView, HStack spacing 10,每顆為 Capsule
 *   - icon (SF Symbol, caption.bold) + name (subheadline.semibold)
 *   - padding .horizontal 14 / .vertical 8
 *   - selected -> AppTheme.waterBlue background + white foreground + soft shadow
 *   - unselected -> card surface + primary foreground
 *
 * Android note: the iOS SF Symbols are mapped to the closest Material symbol;
 * the canonical icon key stays the SF Symbol name on [DrinkItem.iconKey].
 * Touch target is padded to 48dp while the visible capsule keeps the iOS height.
 */
@Composable
fun DrinkSelectorBar(
    drinks: List<DrinkItem>,
    selectedDrinkId: String,
    onDrinkSelected: (DrinkItem) -> Unit,
    modifier: Modifier = Modifier
) {
    LazyRow(
        modifier = modifier.fillMaxWidth(),
        // iOS: HStack(spacing: 10).padding(.horizontal, 2)
        contentPadding = PaddingValues(horizontal = 2.dp),
        horizontalArrangement = Arrangement.spacedBy(10.dp)
    ) {
        items(drinks, key = { it.id }) { drink ->
            val isSelected = drink.id == selectedDrinkId
            Box(
                modifier = Modifier
                    .heightIn(min = 48.dp)
                    .clip(CircleShape)
                    .clickable { onDrinkSelected(drink) },
                contentAlignment = Alignment.Center
            ) {
                Row(
                    modifier = Modifier
                        .clip(CircleShape)
                        .then(
                            if (isSelected) {
                                Modifier.shadow(
                                    elevation = 3.dp,
                                    shape = CircleShape,
                                    ambientColor = AppTheme.waterBlue.copy(alpha = 0.3f),
                                    spotColor = AppTheme.waterBlue.copy(alpha = 0.3f)
                                )
                            } else {
                                Modifier
                            }
                        )
                        .background(
                            if (isSelected) AppTheme.waterBlue else MaterialTheme.colorScheme.surface
                        )
                        .padding(horizontal = 14.dp, vertical = 8.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Icon(
                        imageVector = drinkIcon(drink.iconKey),
                        contentDescription = null,
                        // iOS .foregroundStyle(isSelected ? .white : .primary) applies to the icon too
                        tint = if (isSelected) Color.White else MaterialTheme.colorScheme.onSurface,
                        modifier = Modifier.size(14.dp)
                    )
                    Spacer(modifier = Modifier.width(5.dp))
                    Text(
                        text = stringResource(CatalogStrings.drinkNameRes(drink.id)),
                        fontSize = 15.sp,               // iOS .subheadline
                        fontWeight = FontWeight.SemiBold,
                        color = if (isSelected) Color.White else MaterialTheme.colorScheme.onSurface
                    )
                }
            }
        }
    }
}

/** Maps the iOS SF Symbol name (source of truth) to the closest Material symbol. */
fun drinkIcon(iconKey: String): ImageVector = when (iconKey) {
    "drop.fill" -> Icons.Filled.WaterDrop
    "bubbles.and.sparkles.fill" -> Icons.Filled.BubbleChart
    "leaf.fill" -> Icons.Filled.Eco
    "cup.and.saucer.fill" -> Icons.Filled.LocalCafe
    "waterbottle.fill" -> Icons.Filled.LocalDrink
    "wineglass.fill" -> Icons.Filled.WineBar
    else -> Icons.Filled.WaterDrop
}
