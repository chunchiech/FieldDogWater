package com.andy.fielddogwater.features.dogs

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.items
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Star
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.FilterChip
import androidx.compose.material3.FilterChipDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.andy.fielddogwater.R
import com.andy.fielddogwater.domain.model.DogMood
import com.andy.fielddogwater.domain.model.DogRarity
import com.andy.fielddogwater.domain.model.DogUnlockStatus
import com.andy.fielddogwater.ui.components.DogOutlineView
import com.andy.fielddogwater.ui.components.DogVisualView
import com.andy.fielddogwater.ui.components.GlassCard
import com.andy.fielddogwater.ui.components.PremiumBadge
import com.andy.fielddogwater.ui.components.RarityTagView
import com.andy.fielddogwater.ui.theme.AppTheme
import com.andy.fielddogwater.ui.i18n.CatalogStrings

@Composable
fun DogsScreen(
    viewModel: DogGalleryViewModel,
    onNavigateBack: () -> Unit = {},
    onNavigateToPremium: () -> Unit = {},
    modifier: Modifier = Modifier
) {
    val state by viewModel.uiState.collectAsState()

    Column(
        modifier = modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background)
            .padding(horizontal = 16.dp)
    ) {
        Spacer(modifier = Modifier.height(10.dp))

        // 1. Header (Title, Collection Progress & PRO button)
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Column {
                Text(
                    text = stringResource(R.string.dog_gallery_title),
                    style = MaterialTheme.typography.headlineMedium,
                    fontWeight = FontWeight.Bold,
                    color = AppTheme.paddyGreen
                )
                Text(
                    text = stringResource(R.string.dog_adopted_count_format, state.adoptedCount, state.totalCount),
                    style = MaterialTheme.typography.bodyMedium,
                    fontWeight = FontWeight.SemiBold,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }

            Box(
                modifier = Modifier
                    .clip(RoundedCornerShape(14.dp))
                    .clickable(onClick = onNavigateToPremium)
            ) {
                PremiumBadge()
            }
        }

        Spacer(modifier = Modifier.height(8.dp))

        // Collection Progress Bar
        val collectionProgress = if (state.totalCount > 0) state.adoptedCount.toFloat() / state.totalCount.toFloat() else 0f
        LinearProgressIndicator(
            progress = { collectionProgress },
            modifier = Modifier
                .fillMaxWidth()
                .height(6.dp)
                .clip(RoundedCornerShape(3.dp)),
            color = AppTheme.paddyGreen,
            trackColor = MaterialTheme.colorScheme.surfaceVariant
        )

        Spacer(modifier = Modifier.height(14.dp))

        // 2. Active Companion Mascot Card
        state.currentCompanion?.let { companion ->
            GlassCard(
                modifier = Modifier.fillMaxWidth(),
                cornerRadius = AppTheme.cardRadius,
                backgroundColor = MaterialTheme.colorScheme.surface
            ) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(14.dp)
                ) {
                    DogVisualView(
                        dog = companion,
                        mood = DogMood.CHEERFUL,
                        size = 72.dp
                    )

                    Column(modifier = Modifier.weight(1f)) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Text(
                                text = stringResource(R.string.dog_companion_label_format, stringResource(CatalogStrings.dogNameRes(companion.id))), // localized via CatalogStrings
                                style = MaterialTheme.typography.titleMedium,
                                fontWeight = FontWeight.Bold
                            )
                            Spacer(modifier = Modifier.width(6.dp))
                            RarityTagView(rarity = companion.rarity)
                        }
                        Text(
                            text = stringResource(CatalogStrings.dogFeatureRes(companion.id)).ifBlank { stringResource(CatalogStrings.dogDescRes(companion.id)) }, // localized via CatalogStrings
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis
                        )
                    }
                }
            }
            Spacer(modifier = Modifier.height(12.dp))
        }

        // 3. Rarity Filter Chips
        LazyRow(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            item {
                val isSelected = (state.selectedFilter == null)
                FilterChip(
                    selected = isSelected,
                    onClick = { viewModel.onFilterSelected(null) },
                    label = { Text(stringResource(R.string.dog_filter_all_count, state.totalCount)) },
                    colors = FilterChipDefaults.filterChipColors(
                        selectedContainerColor = AppTheme.freshSprout.copy(alpha = 0.25f),
                        selectedLabelColor = AppTheme.paddyGreen
                    )
                )
            }
            items(DogRarity.entries) { rarity ->
                val isSelected = (state.selectedFilter == rarity)
                FilterChip(
                    selected = isSelected,
                    onClick = { viewModel.onFilterSelected(rarity) },
                    label = { Text(stringResource(CatalogStrings.dogRarityTitleRes(rarity))) }, // localized via CatalogStrings
                    colors = FilterChipDefaults.filterChipColors(
                        selectedContainerColor = AppTheme.freshSprout.copy(alpha = 0.25f),
                        selectedLabelColor = AppTheme.paddyGreen
                    )
                )
            }
        }

        Spacer(modifier = Modifier.height(12.dp))

        // 4. Dog Grid Cards (2 columns)
        LazyVerticalGrid(
            columns = GridCells.Fixed(2),
            modifier = Modifier.fillMaxSize(),
            contentPadding = PaddingValues(bottom = 24.dp),
            horizontalArrangement = Arrangement.spacedBy(12.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            items(state.filteredDogs, key = { it.dog.id }) { dogStatus ->
                DogGridCard(
                    dogStatus = dogStatus,
                    onClick = { viewModel.showDogDetail(dogStatus) }
                )
            }
        }
    }

    // Modal Bottom Sheet Detail
    state.selectedDetailDog?.let { detail ->
        DogDetailDialog(
            dogStatus = detail,
            onDismiss = { viewModel.dismissDetail() },
            onSelectCompanion = { viewModel.selectCompanion(it) }
        )
    }

    // Encounter / Adopt Dialog
    state.pendingEncounterDog?.let { encounterDog ->
        EncounterAdoptDialog(
            dog = encounterDog,
            onAdopt = { viewModel.adoptEncounteredDog() },
            onDismiss = { viewModel.dismissEncounter() }
        )
    }
}

@Composable
fun DogGridCard(
    dogStatus: DogUnlockStatus,
    onClick: () -> Unit
) {
    val dog = dogStatus.dog
    val isUnlocked = dogStatus.isUnlocked
    val isAway = dogStatus.isAway
    val isCompanion = dogStatus.isCurrentCompanion

    val shape = RoundedCornerShape(18.dp)

    Box(
        modifier = Modifier
            .fillMaxWidth()
            .shadow(
                elevation = if (isUnlocked) 3.dp else 1.dp,
                shape = shape,
                ambientColor = Color.Black.copy(alpha = 0.04f),
                spotColor = Color.Black.copy(alpha = 0.04f)
            )
            .clip(shape)
            .background(
                when {
                    isCompanion -> AppTheme.freshSprout.copy(alpha = 0.12f)
                    isAway -> Color(0xFFFFFBEA)
                    isUnlocked -> MaterialTheme.colorScheme.surface
                    else -> MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.6f)
                }
            )
            .border(
                width = 1.dp,
                color = when {
                    isCompanion -> AppTheme.paddyGreen.copy(alpha = 0.5f)
                    isAway -> Color(0xFFFFD54F)
                    isUnlocked -> MaterialTheme.colorScheme.outline.copy(alpha = 0.12f)
                    else -> Color(0xFFC9DDE0).copy(alpha = 0.5f)
                },
                shape = shape
            )
            .clickable(onClick = onClick)
            .padding(14.dp),
        contentAlignment = Alignment.Center
    ) {
        Column(
            horizontalAlignment = Alignment.CenterHorizontally,
            modifier = Modifier.fillMaxWidth()
        ) {
            // Visual / Mascot
            Box(
                modifier = Modifier
                    .size(80.dp),
                contentAlignment = Alignment.Center
            ) {
                if (isUnlocked) {
                    DogVisualView(
                        dog = dog,
                        mood = if (isCompanion) DogMood.CHEERFUL else DogMood.PLAYFUL,
                        size = 76.dp,
                        isAnimated = false
                    )
                } else {
                    DogOutlineView(
                        dog = dog,
                        size = 68.dp
                    )
                }
            }

            Spacer(modifier = Modifier.height(10.dp))

            // Dog Name
            Text(
                text = if (isUnlocked) stringResource(CatalogStrings.dogNameRes(dog.id)) else stringResource(R.string.dog_mystery_name), // localized via CatalogStrings
                style = MaterialTheme.typography.titleSmall,
                fontWeight = FontWeight.Bold,
                textAlign = TextAlign.Center,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
                color = if (isUnlocked) MaterialTheme.colorScheme.onSurface else MaterialTheme.colorScheme.onSurfaceVariant
            )

            Spacer(modifier = Modifier.height(4.dp))

            // Status Tag
            when {
                isCompanion -> {
                    Box(
                        modifier = Modifier
                            .clip(RoundedCornerShape(8.dp))
                            .background(AppTheme.paddyGreen.copy(alpha = 0.15f))
                            .padding(horizontal = 6.dp, vertical = 2.dp)
                    ) {
                        Text(
                            text = stringResource(R.string.dog_in_use_status),
                            fontSize = 11.sp,
                            fontWeight = FontWeight.Bold,
                            color = AppTheme.paddyGreen
                        )
                    }
                }
                isAway -> {
                    Box(
                        modifier = Modifier
                            .clip(RoundedCornerShape(8.dp))
                            .background(Color(0xFFFFF176).copy(alpha = 0.4f))
                            .padding(horizontal = 6.dp, vertical = 2.dp)
                    ) {
                        Text(
                            text = stringResource(R.string.dog_away_status),
                            fontSize = 11.sp,
                            fontWeight = FontWeight.Bold,
                            color = Color(0xFFB78103)
                        )
                    }
                }
                isUnlocked -> {
                    RarityTagView(rarity = dog.rarity)
                }
                else -> {
                    Text(
                        text = stringResource(R.string.dog_awaiting_status),
                        style = MaterialTheme.typography.labelSmall,
                        color = Color(0xFF78909C)
                    )
                }
            }
        }
    }
}
