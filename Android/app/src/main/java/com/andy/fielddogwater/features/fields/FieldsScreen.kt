package com.andy.fielddogwater.features.fields

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.requiredWidthIn
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.GridItemSpan
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.items
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AutoAwesome
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.Lock
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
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
import androidx.compose.ui.platform.LocalContext
import android.content.Context
import com.andy.fielddogwater.R
import com.andy.fielddogwater.catalog.FieldCatalog
import com.andy.fielddogwater.domain.model.DogMood
import com.andy.fielddogwater.domain.model.FieldScene
import com.andy.fielddogwater.domain.model.FieldStage
import com.andy.fielddogwater.domain.model.FieldTheme
import com.andy.fielddogwater.ui.components.CountrysideHeaderCard
import com.andy.fielddogwater.ui.components.DogVisualView
import com.andy.fielddogwater.ui.components.FieldVectorSceneView
import com.andy.fielddogwater.ui.components.GlassCard
import com.andy.fielddogwater.ui.components.PremiumBadge
import com.andy.fielddogwater.ui.theme.AppTheme
import com.andy.fielddogwater.ui.i18n.CatalogStrings

/**
 * Port of iOS `Views/Field/FieldView.swift`.
 *
 * Hierarchy matches iOS: active-field hero (vector scene + companion badge +
 * name/stage/percent) -> growth milestones card -> theme filter chips ->
 * 2-column field collection grid with the same status badges.
 *
 * Field ids, order, colours, theme + PRO rules all come from [FieldCatalog],
 * which mirrors iOS `FieldCatalog.swift`.
 */
@Composable
fun FieldsScreen(
    viewModel: FieldsViewModel,
    modifier: Modifier = Modifier,
    onNavigateToPremium: () -> Unit = {}
) {
    val state by viewModel.uiState.collectAsState()
    val context = LocalContext.current

    // Local screen state only — the same lifetime as the previous implementation.
    var selectedTheme by remember { mutableStateOf<FieldTheme?>(null) }
    var activeFieldId by remember { mutableStateOf(FieldCatalog.getDefaultField(context).id) }

    val activeField = remember(activeFieldId, context) { FieldCatalog.field(context, activeFieldId) }
    val filteredFields = remember(selectedTheme, context) {
        val fields = FieldCatalog.getAllFields(context)
        if (selectedTheme == null) fields
        else fields.filter { it.theme == selectedTheme }
    }

    val currentStage = state.currentStage

    LazyVerticalGrid(
        columns = GridCells.Fixed(2),
        modifier = modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background),
        contentPadding = PaddingValues(start = 18.dp, end = 18.dp, top = 10.dp, bottom = 32.dp),
        horizontalArrangement = Arrangement.spacedBy(14.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        item(span = { GridItemSpan(maxLineSpan) }) {
            PageHeader()
        }

        item(span = { GridItemSpan(maxLineSpan) }) {
            ActiveFieldHero(
                field = activeField,
                stage = currentStage,
                state = state
            )
        }

        item(span = { GridItemSpan(maxLineSpan) }) {
            StageMilestonesCard(
                currentStage = currentStage,
                progress = state.summary.progress
            )
        }

        item(span = { GridItemSpan(maxLineSpan) }) {
            ThemeFilterRow(
                selectedTheme = selectedTheme,
                onSelect = { selectedTheme = it },
                context = context
            )
        }

        items(filteredFields, key = { it.id }) { scene ->
            FieldCard(
                scene = scene,
                isCurrent = scene.id == activeField.id,
                currentStage = currentStage,
                isPro = state.isPro,
                onSelect = { activeFieldId = scene.id },
                onNavigateToPremium = onNavigateToPremium
            )
        }
    }
}

@Composable
private fun PageHeader() {
    Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
        // iOS shows .navigationTitle(field_nav_title) with no subtitle beneath it.
        Text(
            text = stringResource(R.string.field_nav_title),
            style = MaterialTheme.typography.headlineMedium,
            fontWeight = FontWeight.Bold,
            color = AppTheme.paddyGreen
        )
    }
}

/** iOS `activeFieldHeroSection`. */
@Composable
private fun ActiveFieldHero(
    field: FieldScene,
    stage: FieldStage,
    state: FieldsUiState
) {
    Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
        Box {
            FieldVectorSceneView(
                scene = field,
                stage = stage,
                height = 200.dp,
                modifier = Modifier.fillMaxWidth()
            )

            // Active companion mascot badge
            state.companionDog?.let { dog ->
                Row(
                    modifier = Modifier
                        .align(Alignment.BottomEnd)
                        .padding(10.dp)
                        // iOS: Capsule().fill(cardSurface).shadow(black 10%, radius 4, y 2)
                        .shadow(
                            elevation = 4.dp,
                            shape = CircleShape,
                            ambientColor = Color.Black.copy(alpha = 0.10f),
                            spotColor = Color.Black.copy(alpha = 0.10f)
                        )
                        .clip(CircleShape)
                        .background(MaterialTheme.colorScheme.surface)
                        .padding(horizontal = 8.dp, vertical = 4.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Box(
                        modifier = Modifier
                            .size(38.dp)
                            .clip(CircleShape)
                    ) {
                        DogVisualView(
                            dog = dog,
                            // iOS uses viewModel.currentDogMood == DogMood.from(progress:)
                            mood = DogMood.fromProgress(state.summary.progress),
                            size = 38.dp,
                            isAnimated = false
                        )
                    }
                    Spacer(modifier = Modifier.width(6.dp))
                    Text(
                        text = stringResource(CatalogStrings.dogNameRes(dog.id)),
                        fontSize = 11.sp,
                        fontWeight = FontWeight.Bold,
                        color = MaterialTheme.colorScheme.onSurface
                    )
                }
            }
        }

        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 4.dp)
        ) {
            Column(
                modifier = Modifier
                    .weight(1f)
                    .widthIn(min = 0.dp),
                verticalArrangement = Arrangement.spacedBy(2.dp)
            ) {
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    // Layout fix: the field NAME is the flexible child here, the
                    // "(Stage)" label is not. Compose's Row measures every
                    // unweighted child FIRST (subtracting the space already used)
                    // and only gives the leftover to weighted children, so making
                    // the name the weighted one guarantees the parenthesised label
                    // is measured against the full row width and keeps its
                    // intrinsic size. Previously neither text had a weight: the
                    // 20sp name was measured first and ate the whole row, leaving
                    // ~1 character of maxWidth for "(Wasteland)", which has no
                    // maxLines limit, so Compose broke it character-by-character
                    // and it rendered vertically as "( W a s t e l a n d )".
                    Text(
                        text = stringResource(CatalogStrings.fieldNameRes(field.id)),
                        fontSize = 20.sp,
                        fontWeight = FontWeight.Bold,
                        color = MaterialTheme.colorScheme.onSurface,
                        maxLines = 2,
                        softWrap = true,
                        overflow = TextOverflow.Ellipsis,
                        modifier = Modifier.weight(1f, fill = false)
                    )
                    Text(
                        text = stringResource(R.string.field_stage_paren_format, stringResource(CatalogStrings.stageTitleRes(stage))),
                        fontSize = 15.sp,
                        fontWeight = FontWeight.SemiBold,
                        color = AppTheme.paddyGreen,
                        // iOS FieldView applies .lineLimit(1) to this label. With
                        // softWrap = false the label can never be broken
                        // character-by-character, and requiredWidthIn guarantees it
                        // the 60dp horizontal floor even if the row is narrow.
                        maxLines = 1,
                        softWrap = false,
                        overflow = TextOverflow.Ellipsis,
                        modifier = Modifier.requiredWidthIn(min = STAGE_LABEL_MIN_WIDTH)
                    )
                }
                Text(
                    text = stringResource(CatalogStrings.stageTitleRes(stage)),
                    fontSize = 12.sp,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    maxLines = 1,
                    softWrap = false,
                    overflow = TextOverflow.Ellipsis
                )
            }

            Spacer(modifier = Modifier.width(12.dp))

            Column(
                // This was `weight(0f, fill = false)` — a no-op, because Compose
                // only treats `weight > 0f` as a flexible child. The status column
                // was therefore measured as a fixed intrinsic-width sibling and
                // reserved the full width of "0 ml / 2100 ml" (softWrap = false)
                // before the name/stage column received any space, which is what
                // starved the "(Stage)" label. The only flexible child in this Row
                // is now the left column (weight(1f) above).
                horizontalAlignment = Alignment.End
            ) {
                Text(
                    text = "${(state.summary.progress.coerceIn(0f, 1f) * 100).toInt()}%",
                    fontSize = 20.sp,
                    fontWeight = FontWeight.Black,
                    color = AppTheme.paddyGreen
                )
                Text(
                    text = "${state.summary.effectiveHydrationMl.toInt()} ml / ${state.summary.dailyGoalMl.toInt()} ml",
                    fontSize = 11.sp,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    maxLines = 1,
                    softWrap = false,
                    overflow = TextOverflow.Ellipsis
                )
            }
        }
    }
}

/**
 * Growth-milestone grid layout.
 *
 * A single six-cell `Row` gave every stage only ~47dp on a 375.6dp-wide phone
 * (the card content is ~303dp), while an English stage label such as "Wasteland"
 * needs ~50dp at 9sp — so it had to be broken mid-word ("Wastelan" / "d").
 * Laying the stages out [STAGE_LABELS_PER_ROW] at a time leaves ~98dp per cell,
 * and [STAGE_LABEL_MIN_WIDTH] is a hard horizontal floor (enforced with
 * `requiredWidthIn`, which wins over the parent's constraints) so a label can
 * never be squeezed towards one character per line again.
 */
private const val STAGE_LABELS_PER_ROW = 3

/**
 * Hard horizontal floor for a stage label — the hero "(Wasteland)" chip and the
 * growth-milestone names. 60dp leaves headroom for the ~50dp an English label
 * such as "Wasteland" needs at 9sp.
 */
private val STAGE_LABEL_MIN_WIDTH = 60.dp

/** iOS `stageMilestonesCard`. */
@Composable
private fun StageMilestonesCard(
    currentStage: FieldStage,
    progress: Float
) {
    CountrysideHeaderCard(
        title = stringResource(R.string.field_growth_milestones),
        subtitle = stringResource(R.string.field_milestones_subtitle),
        icon = {
            Icon(
                imageVector = Icons.Default.AutoAwesome,
                contentDescription = null,
                tint = AppTheme.paddyGreen,
                modifier = Modifier.size(20.dp)
            )
        }
    ) {
        Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(10.dp)
                    .clip(CircleShape)
                    .background(MaterialTheme.colorScheme.surfaceVariant)
            ) {
                Box(
                    modifier = Modifier
                        .fillMaxWidth(progress.coerceIn(0f, 1f))
                        .fillMaxHeight()
                        .clip(CircleShape)
                        .background(AppTheme.paddyGradient)
                )
            }

            // Six labels in one Row left ~47dp per stage on a 375.6dp-wide phone
            // (the card content is ~303dp) while an English label such as
            // "Wasteland" needs ~50dp at 9sp, so it had to break mid-word
            // ("Wastelan" / "d"). Lay the stages out in rows of three (~98dp per
            // cell) and pin a hard 60dp horizontal floor with requiredWidthIn so a
            // label can never be compressed towards one character per line.
            val currentIndex = FieldStage.entries.indexOf(currentStage)
            FieldStage.entries.withIndex().chunked(STAGE_LABELS_PER_ROW).forEach { stageRow ->
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(4.dp)  // iOS HStack spacing 4
                ) {
                    stageRow.forEach { (index, stage) ->
                        val reached = index <= currentIndex
                        Column(
                            modifier = Modifier
                                .weight(1f)
                                .requiredWidthIn(min = STAGE_LABEL_MIN_WIDTH),
                            horizontalAlignment = Alignment.CenterHorizontally,
                            verticalArrangement = Arrangement.spacedBy(4.dp)
                        ) {
                            Box(
                                modifier = Modifier
                                    .size(8.dp)
                                    .clip(CircleShape)
                                    .background(
                                        if (reached) AppTheme.freshSprout
                                        else MaterialTheme.colorScheme.surfaceVariant
                                    )
                            )
                            Text(
                                text = stringResource(CatalogStrings.stageTitleRes(stage)), // localized via CatalogStrings
                                fontSize = 9.sp,
                                fontWeight = if (reached) FontWeight.Bold else FontWeight.Normal,
                                color = if (reached) MaterialTheme.colorScheme.onSurface
                                else MaterialTheme.colorScheme.onSurfaceVariant,
                                maxLines = 2,
                                softWrap = true,
                                overflow = TextOverflow.Ellipsis
                            )
                        }
                    }
                    // Keep a partially filled final row aligned with the rows above.
                    repeat(STAGE_LABELS_PER_ROW - stageRow.size) {
                        Spacer(modifier = Modifier.weight(1f))
                    }
                }
            }
        }
    }
}

/** iOS `themeFilterSection`. */
@Composable
private fun ThemeFilterRow(
    selectedTheme: FieldTheme?,
    onSelect: (FieldTheme?) -> Unit,
    context: Context
) {
    LazyRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
        item {
            FilterCapsule(
                text = stringResource(R.string.field_filter_all_count, FieldCatalog.getAllFields(context).size),
                isSelected = selectedTheme == null,
                onClick = { onSelect(null) }
            )
        }
        items(FieldTheme.entries) { theme ->
            val count = FieldCatalog.getAllFields(context).count { it.theme == theme }
            FilterCapsule(
                text = "${stringResource(CatalogStrings.themeTitleRes(theme))} ($count)", // localized via CatalogStrings
                isSelected = selectedTheme == theme,
                onClick = { onSelect(theme) }
            )
        }
    }
}

@Composable
private fun FilterCapsule(
    text: String,
    isSelected: Boolean,
    onClick: () -> Unit
) {
    Box(
        modifier = Modifier
            .heightIn(min = 48.dp)
            .clip(CircleShape)
            .clickable(onClick = onClick),
        contentAlignment = Alignment.Center
    ) {
        Text(
            text = text,
            fontSize = 12.sp,
            fontWeight = FontWeight.Bold,
            color = if (isSelected) Color.White else MaterialTheme.colorScheme.onSurface,
            modifier = Modifier
                .clip(CircleShape)
                .background(
                    if (isSelected) AppTheme.paddyGreen else MaterialTheme.colorScheme.surface
                )
                .padding(horizontal = 12.dp, vertical = 7.dp)
        )
    }
}

/** iOS `fieldCollectionGrid` card. */
@Composable
private fun FieldCard(
    scene: FieldScene,
    isCurrent: Boolean,
    currentStage: FieldStage,
    isPro: Boolean,
    onSelect: () -> Unit,
    onNavigateToPremium: () -> Unit
) {
    val isProLocked = scene.premiumRequired && !isPro
    val isFreeLocked = !scene.premiumRequired && !scene.unlockedByDefault
    val isUnlocked = !isProLocked && !isFreeLocked

    val shape = RoundedCornerShape(18.dp)

    Column(
        modifier = Modifier
            .fillMaxWidth()
            // iOS: .shadow(black 4%, radius 6, y 2)
            .shadow(
                elevation = 4.dp,
                shape = shape,
                ambientColor = Color.Black.copy(alpha = 0.04f),
                spotColor = Color.Black.copy(alpha = 0.04f)
            )
            .clip(shape)
            .background(MaterialTheme.colorScheme.surface)
            // iOS strokes only the active card; every other card gets Color.clear.
            .border(
                width = if (isCurrent) 2.dp else 0.dp,
                color = if (isCurrent) AppTheme.paddyGreen else Color.Transparent,
                shape = shape
            )
            .clickable {
                when {
                    isUnlocked -> onSelect()
                    isProLocked -> onNavigateToPremium()
                    else -> Unit
                }
            },
        verticalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        Box(modifier = Modifier.fillMaxWidth()) {
            FieldVectorSceneView(
                scene = scene,
                stage = if (isCurrent) currentStage else FieldStage.RICE_PADDY,
                height = 110.dp,
                modifier = Modifier.fillMaxWidth()
            )

            when {
                isProLocked -> PremiumBadge(modifier = Modifier.align(Alignment.TopEnd).padding(8.dp))
                isFreeLocked -> StatusCapsule(
                    text = stringResource(R.string.field_locked_status),
                    icon = Icons.Filled.Lock,
                    background = Color.Black.copy(alpha = 0.6f),
                    contentColor = Color.White,
                    modifier = Modifier.align(Alignment.TopEnd).padding(8.dp)
                )
                isCurrent -> StatusCapsule(
                    text = stringResource(R.string.field_selected_status),
                    icon = Icons.Filled.Check,
                    background = AppTheme.paddyGreen,
                    contentColor = Color.White,
                    modifier = Modifier.align(Alignment.TopEnd).padding(8.dp)
                )
            }
        }

        Column(
            modifier = Modifier
                .padding(start = 4.dp, end = 4.dp, bottom = 6.dp),
            verticalArrangement = Arrangement.spacedBy(2.dp)
        ) {
            Text(
                text = stringResource(CatalogStrings.fieldNameRes(scene.id)), // localized via CatalogStrings
                fontSize = 15.sp,                       // iOS .subheadline
                fontWeight = FontWeight.Bold,
                color = MaterialTheme.colorScheme.onSurface,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis
            )
            Text(
                text = stringResource(CatalogStrings.fieldDescRes(scene.id)), // localized via CatalogStrings
                fontSize = 11.sp,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                maxLines = 2,
                overflow = TextOverflow.Ellipsis
            )
        }
    }
}

@Composable
private fun StatusCapsule(
    text: String,
    icon: androidx.compose.ui.graphics.vector.ImageVector,
    background: Color,
    contentColor: Color,
    modifier: Modifier = Modifier
) {
    Row(
        modifier = modifier
            .clip(CircleShape)
            .background(background)
            .padding(horizontal = 8.dp, vertical = 4.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(3.dp)
    ) {
        Icon(
            imageVector = icon,
            contentDescription = null,
            tint = contentColor,
            modifier = Modifier.size(11.dp)
        )
        Text(
            text = text,
            fontSize = 11.sp,
            fontWeight = FontWeight.Bold,
            color = contentColor,
            textAlign = TextAlign.Center
        )
    }
}
