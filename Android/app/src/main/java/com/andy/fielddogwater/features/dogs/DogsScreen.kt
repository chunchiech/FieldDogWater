package com.andy.fielddogwater.features.dogs

import androidx.compose.foundation.Image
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
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.Favorite
import androidx.compose.material.icons.filled.Lock
import androidx.compose.material.icons.filled.Pets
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
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.painterResource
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
import com.andy.fielddogwater.ui.components.CountrysideHeaderCard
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
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    Image(
                        painter = painterResource(id = R.drawable.ic_apple_dog_companion),
                        contentDescription = null,
                        modifier = Modifier.size(24.dp)
                    )
                    Text(
                        text = stringResource(R.string.dog_gallery_title),
                        style = MaterialTheme.typography.headlineMedium,
                        fontWeight = FontWeight.Bold,
                        color = AppTheme.paddyGreen
                    )
                }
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
            CountrysideHeaderCard(
                title = stringResource(R.string.dog_current_partner),
                subtitle = stringResource(CatalogStrings.dogRarityTitleRes(companion.rarity)),
                icon = {
                    Icon(
                        imageVector = Icons.Default.Pets,
                        contentDescription = null,
                        tint = AppTheme.paddyGreen,
                        modifier = Modifier.size(16.dp)
                    )
                }
            ) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(16.dp)
                ) {
                    DogVisualView(
                        dog = companion,
                        mood = DogMood.CHEERFUL,
                        size = 96.dp
                    )

                    Column(
                        modifier = Modifier.weight(1f),
                        verticalArrangement = Arrangement.spacedBy(6.dp)
                    ) {
                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(6.dp)
                        ) {
                            Text(
                                text = stringResource(CatalogStrings.dogNameRes(companion.id)),
                                style = MaterialTheme.typography.titleMedium,
                                fontWeight = FontWeight.Black
                            )
                            RarityTagView(rarity = companion.rarity)
                        }

                        Text(
                            text = stringResource(CatalogStrings.dogDescRes(companion.id)),
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            maxLines = 2,
                            overflow = TextOverflow.Ellipsis
                        )

                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(4.dp)
                        ) {
                            Icon(
                                imageVector = Icons.Filled.Favorite,
                                contentDescription = null,
                                tint = Color(0xFFE91E63),
                                modifier = Modifier.size(12.dp)
                            )
                            Text(
                                text = stringResource(R.string.dog_mood_CHEERFUL_dialogue),
                                style = MaterialTheme.typography.labelSmall,
                                fontWeight = FontWeight.Medium,
                                color = AppTheme.paddyGreen,
                                maxLines = 1
                            )
                        }
                    }
                }
            }
            Spacer(modifier = Modifier.height(14.dp))
        }

        // 3. Rarity Filter Bar (Capsule buttons matching iOS galleryFilterBar)
        LazyRow(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            item {
                val isSelected = (state.selectedFilter == null)
                Box(
                    modifier = Modifier
                        .shadow(
                            elevation = if (isSelected) 3.dp else 0.dp,
                            shape = CircleShape,
                            ambientColor = if (isSelected) AppTheme.paddyGreen.copy(alpha = 0.3f) else Color.Transparent,
                            spotColor = if (isSelected) AppTheme.paddyGreen.copy(alpha = 0.3f) else Color.Transparent
                        )
                        .clip(CircleShape)
                        .background(if (isSelected) AppTheme.paddyGreen else MaterialTheme.colorScheme.surface)
                        .clickable { viewModel.onFilterSelected(null) }
                        .padding(horizontal = 12.dp, vertical = 7.dp)
                ) {
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(4.dp)
                    ) {
                        Icon(
                            imageVector = Icons.Default.Pets,
                            contentDescription = null,
                            tint = if (isSelected) Color.White else MaterialTheme.colorScheme.onSurface,
                            modifier = Modifier.size(10.dp)
                        )
                        Text(
                            text = stringResource(R.string.dog_filter_all_count, state.totalCount),
                            style = MaterialTheme.typography.labelMedium,
                            fontWeight = FontWeight.Bold,
                            color = if (isSelected) Color.White else MaterialTheme.colorScheme.onSurface
                        )
                    }
                }
            }
            items(DogRarity.entries) { rarity ->
                val isSelected = (state.selectedFilter == rarity)
                val count = state.dogs.count { it.dog.rarity == rarity }
                val badgeColor = when (rarity) {
                    DogRarity.COMMON -> AppTheme.paddyGreen
                    DogRarity.RARE -> AppTheme.waterBlue
                    DogRarity.EPIC -> Color(0xFF9B51E0)
                    DogRarity.LEGENDARY -> AppTheme.riceGold
                }
                Box(
                    modifier = Modifier
                        .shadow(
                            elevation = if (isSelected) 3.dp else 0.dp,
                            shape = CircleShape,
                            ambientColor = if (isSelected) badgeColor.copy(alpha = 0.3f) else Color.Transparent,
                            spotColor = if (isSelected) badgeColor.copy(alpha = 0.3f) else Color.Transparent
                        )
                        .clip(CircleShape)
                        .background(if (isSelected) badgeColor else MaterialTheme.colorScheme.surface)
                        .clickable { viewModel.onFilterSelected(rarity) }
                        .padding(horizontal = 12.dp, vertical = 7.dp)
                ) {
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(4.dp)
                    ) {
                        Icon(
                            imageVector = Icons.Default.Star,
                            contentDescription = null,
                            tint = if (isSelected) Color.White else MaterialTheme.colorScheme.onSurface,
                            modifier = Modifier.size(10.dp)
                        )
                        Text(
                            text = "${stringResource(CatalogStrings.dogRarityTitleRes(rarity))} ($count)",
                            style = MaterialTheme.typography.labelMedium,
                            fontWeight = FontWeight.Bold,
                            color = if (isSelected) Color.White else MaterialTheme.colorScheme.onSurface
                        )
                    }
                }
            }
        }

        Spacer(modifier = Modifier.height(14.dp))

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

    if (isUnlocked) {
        // Unlocked 2D Dog Card (Mirrors iOS unlockedDogCard)
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .shadow(
                    elevation = 2.dp,
                    shape = shape,
                    ambientColor = Color.Black.copy(alpha = 0.04f),
                    spotColor = Color.Black.copy(alpha = 0.04f)
                )
                .clip(shape)
                .background(MaterialTheme.colorScheme.surface)
                .border(
                    width = if (isCompanion) 2.dp else 1.dp,
                    color = if (isCompanion) AppTheme.paddyGreen else MaterialTheme.colorScheme.outline.copy(alpha = 0.08f),
                    shape = shape
                )
                .clickable(onClick = onClick)
                .padding(vertical = 12.dp, horizontal = 6.dp),
            contentAlignment = Alignment.Center
        ) {
            Column(
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(8.dp),
                modifier = Modifier.fillMaxWidth()
            ) {
                // Circular Stage (92x92) with RadialGradient
                Box(
                    modifier = Modifier
                        .size(92.dp)
                        .clip(CircleShape)
                        .background(
                            Brush.radialGradient(
                                colors = listOf(
                                    AppTheme.dogYellow.copy(alpha = 0.18f),
                                    MaterialTheme.colorScheme.surface
                                )
                            )
                        ),
                    contentAlignment = Alignment.Center
                ) {
                    DogVisualView(
                        dog = dog,
                        mood = if (isCompanion) DogMood.CHEERFUL else DogMood.PLAYFUL,
                        size = 78.dp,
                        isAnimated = false
                    )

                    // Top Badges
                    if (isCompanion) {
                        Box(
                            modifier = Modifier
                                .align(Alignment.TopEnd)
                                .size(20.dp)
                                .clip(CircleShape)
                                .background(Color.White),
                            contentAlignment = Alignment.Center
                        ) {
                            Icon(
                                imageVector = Icons.Filled.CheckCircle,
                                contentDescription = null,
                                tint = AppTheme.paddyGreen,
                                modifier = Modifier.size(18.dp)
                            )
                        }
                    } else if (isAway) {
                        Box(
                            modifier = Modifier
                                .align(Alignment.TopEnd)
                                .clip(CircleShape)
                                .background(Color(0xFFFFA000).copy(alpha = 0.18f))
                                .padding(horizontal = 6.dp, vertical = 2.dp)
                        ) {
                            Text(
                                text = stringResource(R.string.dog_away_status),
                                fontSize = 10.sp,
                                fontWeight = FontWeight.Bold,
                                color = Color(0xFFE65100)
                            )
                        }
                    }
                }

                // Dog Details: Name, Breed, RarityTag
                Column(
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(3.dp),
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Text(
                        text = stringResource(CatalogStrings.dogNameRes(dog.id)),
                        style = MaterialTheme.typography.bodyMedium,
                        fontWeight = FontWeight.Bold,
                        textAlign = TextAlign.Center,
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis,
                        color = MaterialTheme.colorScheme.onSurface
                    )

                    Text(
                        text = stringResource(R.string.dog_breed_pastoral),
                        style = MaterialTheme.typography.labelSmall,
                        textAlign = TextAlign.Center,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                        maxLines = 1
                    )

                    RarityTagView(rarity = dog.rarity)
                }
            }
        }
    } else {
        // Locked Dog Card (Mirrors iOS lockedDogCard: pale mint background #EAF9FA)
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .shadow(
                    elevation = 1.dp,
                    shape = shape,
                    ambientColor = Color.Black.copy(alpha = 0.02f),
                    spotColor = Color.Black.copy(alpha = 0.02f)
                )
                .clip(shape)
                .background(Color(0xFFEAF9FA))
                .clickable(onClick = onClick)
                .padding(vertical = 12.dp, horizontal = 6.dp),
            contentAlignment = Alignment.Center
        ) {
            // Top-Right Delicate Lock Icon
            Icon(
                imageVector = Icons.Filled.Lock,
                contentDescription = null,
                tint = Color(0xFFAAC3C6),
                modifier = Modifier
                    .align(Alignment.TopEnd)
                    .padding(8.dp)
                    .size(14.dp)
            )

            Column(
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(8.dp),
                modifier = Modifier.fillMaxWidth()
            ) {
                // Dashed Outline in 92x92 stage
                Box(
                    modifier = Modifier.size(92.dp),
                    contentAlignment = Alignment.Center
                ) {
                    DogOutlineView(
                        dog = dog,
                        size = 84.dp
                    )
                }

                // Dog Details: 尚未收留 + Name + spacing filler
                Column(
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(3.dp),
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Text(
                        text = stringResource(R.string.dog_not_adopted),
                        style = MaterialTheme.typography.bodyMedium,
                        fontWeight = FontWeight.Bold,
                        color = Color(0xFF7A9E9F),
                        maxLines = 1
                    )

                    Text(
                        text = stringResource(CatalogStrings.dogNameRes(dog.id)),
                        style = MaterialTheme.typography.labelSmall,
                        fontWeight = FontWeight.Medium,
                        color = Color(0xFF9BB7B8),
                        maxLines = 1
                    )

                    // Spacing filler to match RarityTagView height
                    Text(
                        text = " ",
                        style = MaterialTheme.typography.labelSmall,
                        modifier = Modifier.padding(top = 2.dp)
                    )
                }
            }
        }
    }
}
