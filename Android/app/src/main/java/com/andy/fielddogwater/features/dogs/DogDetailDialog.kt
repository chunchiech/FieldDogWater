package com.andy.fielddogwater.features.dogs

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.Lock
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Text
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.andy.fielddogwater.R
import com.andy.fielddogwater.domain.model.DogMood
import com.andy.fielddogwater.domain.model.DogUnlockStatus
import com.andy.fielddogwater.ui.components.AppButton
import com.andy.fielddogwater.ui.components.DogOutlineView
import com.andy.fielddogwater.ui.components.DogVisualView
import com.andy.fielddogwater.ui.components.RarityTagView
import com.andy.fielddogwater.ui.theme.AppTheme
import com.andy.fielddogwater.ui.i18n.CatalogStrings

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun DogDetailDialog(
    dogStatus: DogUnlockStatus,
    onDismiss: () -> Unit,
    onSelectCompanion: (String) -> Unit
) {
    val dog = dogStatus.dog
    val isUnlocked = dogStatus.isUnlocked
    val isAway = dogStatus.isAway
    val isCompanion = dogStatus.isCurrentCompanion

    val sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)

    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = sheetState,
        containerColor = MaterialTheme.colorScheme.surface,
        shape = RoundedCornerShape(topStart = 24.dp, topEnd = 24.dp)
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 24.dp)
                .padding(bottom = 32.dp)
                .navigationBarsPadding(),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            // 1. Large Mascot Visual Hero
            Box(
                modifier = Modifier
                    .size(160.dp)
                    .clip(RoundedCornerShape(20.dp))
                    .background(
                        if (isUnlocked) AppTheme.waterLight.copy(alpha = 0.35f) else Color(0xFFF0F4F2)
                    )
                    .border(
                        1.dp,
                        if (isUnlocked) AppTheme.waterBlue.copy(alpha = 0.2f) else Color(0xFFC9DDE0),
                        RoundedCornerShape(20.dp)
                    ),
                contentAlignment = Alignment.Center
            ) {
                if (isUnlocked) {
                    DogVisualView(
                        dog = dog,
                        mood = DogMood.CHEERFUL,
                        size = 140.dp
                    )
                } else {
                    DogOutlineView(
                        dog = dog,
                        size = 110.dp
                    )
                }
            }

            Spacer(modifier = Modifier.height(16.dp))

            // 2. Dog Name & Rarity Badge
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.Center
            ) {
                Text(
                    text = if (isUnlocked) stringResource(CatalogStrings.dogNameRes(dog.id)) else stringResource(R.string.dog_mystery_name), // localized via CatalogStrings
                    style = MaterialTheme.typography.headlineMedium,
                    fontWeight = FontWeight.Bold,
                    color = MaterialTheme.colorScheme.onSurface
                )
                Spacer(modifier = Modifier.width(8.dp))
                RarityTagView(rarity = dog.rarity)
            }

            Spacer(modifier = Modifier.height(4.dp))

            Text(
                text = stringResource(R.string.dog_meta_format, stringResource(R.string.dog_breed_pastoral), stringResource(CatalogStrings.dogCoatTitleRes(dog.coatColor)), stringResource(CatalogStrings.dogEarTitleRes(dog.earType))), // localized via CatalogStrings
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )

            Spacer(modifier = Modifier.height(14.dp))

            // 3. Away Dog Notice
            if (isAway) {
                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clip(RoundedCornerShape(12.dp))
                        .background(Color(0xFFFFF9E6))
                        .border(1.dp, Color(0xFFFFD54F), RoundedCornerShape(12.dp))
                        .padding(12.dp)
                ) {
                    Column {
                        Text(
                            text = stringResource(R.string.dog_detail_away_title),
                            style = MaterialTheme.typography.titleSmall,
                            fontWeight = FontWeight.Bold,
                            color = Color(0xFFB78103)
                        )
                        Spacer(modifier = Modifier.height(2.dp))
                        Text(
                            text = stringResource(R.string.dog_detail_away_desc),
                            style = MaterialTheme.typography.bodySmall,
                            color = Color(0xFF8D6200)
                        )
                    }
                }
                Spacer(modifier = Modifier.height(14.dp))
            }

            // 4. Description & Details Card
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .clip(RoundedCornerShape(16.dp))
                    .background(MaterialTheme.colorScheme.surfaceVariant)
                    .padding(16.dp)
            ) {
                Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
                    if (isUnlocked) {
                        Text(
                            text = dog.description, // localized via CatalogStrings
                            style = MaterialTheme.typography.bodyMedium,
                            color = MaterialTheme.colorScheme.onSurface
                        )
                        if (stringResource(CatalogStrings.dogFeatureRes(dog.id)).isNotBlank()) {
                            Text(
                                text = stringResource(R.string.dog_features_format, stringResource(CatalogStrings.dogFeatureRes(dog.id))), // localized via CatalogStrings
                                style = MaterialTheme.typography.bodySmall,
                                fontWeight = FontWeight.Medium,
                                color = AppTheme.paddyGreen
                            )
                        }
                    } else {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Icon(
                                imageVector = Icons.Filled.Lock,
                                contentDescription = null,
                                tint = MaterialTheme.colorScheme.onSurfaceVariant,
                                modifier = Modifier.size(16.dp)
                            )
                            Spacer(modifier = Modifier.width(6.dp))
                            Text(
                                text = stringResource(R.string.dog_not_adopted),
                                style = MaterialTheme.typography.titleSmall,
                                fontWeight = FontWeight.Bold
                            )
                        }
                        Text(
                            text = stringResource(R.string.dog_adopt_hint),
                            style = MaterialTheme.typography.bodyMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                }
            }

            Spacer(modifier = Modifier.height(20.dp))

            // 5. Actions / Companion Selection
            when {
                isAway -> {
                    Box(
                        modifier = Modifier
                            .fillMaxWidth()
                            .height(50.dp)
                            .clip(RoundedCornerShape(16.dp))
                            .background(Color(0xFFFFECB3)),
                        contentAlignment = Alignment.Center
                    ) {
                        Text(
                            text = stringResource(R.string.dog_away_cannot_select),
                            fontWeight = FontWeight.Bold,
                            color = Color(0xFF8D6200)
                        )
                    }
                }
                isCompanion -> {
                    Box(
                        modifier = Modifier
                            .fillMaxWidth()
                            .height(50.dp)
                            .clip(RoundedCornerShape(16.dp))
                            .background(AppTheme.freshSprout.copy(alpha = 0.2f))
                            .border(1.dp, AppTheme.paddyGreen, RoundedCornerShape(16.dp)),
                        contentAlignment = Alignment.Center
                    ) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Icon(
                                imageVector = Icons.Filled.Check,
                                contentDescription = null,
                                tint = AppTheme.paddyGreen,
                                modifier = Modifier.size(18.dp)
                            )
                            Spacer(modifier = Modifier.width(6.dp))
                            Text(
                                text = stringResource(R.string.dog_current_companion_badge),
                                style = MaterialTheme.typography.titleSmall,
                                fontWeight = FontWeight.Bold,
                                color = AppTheme.paddyGreen
                            )
                        }
                    }
                }
                isUnlocked -> {
                    AppButton(
                        text = stringResource(R.string.dog_set_companion),
                        onClick = {
                            onSelectCompanion(dog.id)
                            onDismiss()
                        },
                        modifier = Modifier.fillMaxWidth()
                    )
                }
                else -> {
                    Box(
                        modifier = Modifier
                            .fillMaxWidth()
                            .height(50.dp)
                            .clip(RoundedCornerShape(16.dp))
                            .background(MaterialTheme.colorScheme.surfaceVariant),
                        contentAlignment = Alignment.Center
                    ) {
                        Text(
                            text = stringResource(R.string.dog_encounter_hint),
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            fontWeight = FontWeight.Medium
                        )
                    }
                }
            }
        }
    }
}
