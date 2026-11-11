package com.andy.fielddogwater.features.customdrink

import androidx.compose.foundation.background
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
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.filled.AutoAwesome
import androidx.compose.material.icons.filled.Bolt
import androidx.compose.material.icons.filled.BubbleChart
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.Eco
import androidx.compose.material.icons.filled.Favorite
import androidx.compose.material.icons.filled.LocalCafe
import androidx.compose.material.icons.filled.LocalDrink
import androidx.compose.material.icons.filled.Star
import androidx.compose.material.icons.filled.WaterDrop
import androidx.compose.material.icons.filled.WineBar
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.FilterChip
import androidx.compose.material3.FilterChipDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Slider
import androidx.compose.material3.SliderDefaults
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableDoubleStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.annotation.StringRes
import androidx.compose.ui.res.stringResource
import com.andy.fielddogwater.R
import com.andy.fielddogwater.ui.theme.AppTheme
import com.andy.fielddogwater.ui.theme.PaddyGreen

private data class IconOption(val key: String, val icon: ImageVector)

private data class CategoryOption(val id: String, @StringRes val nameRes: Int)

private val availableIcons = listOf(
    IconOption("cup.and.saucer.fill", Icons.Default.LocalCafe),
    IconOption("drop.fill", Icons.Default.WaterDrop),
    IconOption("leaf.fill", Icons.Default.Eco),
    IconOption("wineglass.fill", Icons.Default.WineBar),
    IconOption("waterbottle.fill", Icons.Default.LocalDrink),
    IconOption("bubbles.and.sparkles.fill", Icons.Default.BubbleChart),
    IconOption("star.fill", Icons.Default.Star),
    IconOption("sparkles", Icons.Default.AutoAwesome),
    IconOption("bolt.heart.fill", Icons.Default.Bolt),
    IconOption("heart.fill", Icons.Default.Favorite)
)

private val availableCategories = listOf(
    CategoryOption("tea", R.string.custom_drink_cat_tea),
    CategoryOption("coffee", R.string.custom_drink_cat_coffee),
    CategoryOption("juice", R.string.custom_drink_cat_juice),
    CategoryOption("herbal", R.string.custom_drink_cat_herbal),
    CategoryOption("sparkling", R.string.custom_drink_cat_sparkling),
    CategoryOption("specialty", R.string.custom_drink_cat_specialty)
)

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun CustomDrinkEditorScreen(
    viewModel: CustomDrinkViewModel,
    onNavigateBack: () -> Unit,
    onNavigateToPremium: () -> Unit = {},
    modifier: Modifier = Modifier
) {
    val uiState by viewModel.uiState.collectAsState()

    LaunchedEffect(Unit) {
        viewModel.clearError()
        viewModel.dismissPaywall()
    }

    var name by remember { mutableStateOf("") }
    var selectedCategory by remember { mutableStateOf(availableCategories[0]) }
    var selectedIcon by remember { mutableStateOf("cup.and.saucer.fill") }
    var hydrationCoefficient by remember { mutableDoubleStateOf(0.95) }

    if (uiState.showPaywall) {
        viewModel.dismissPaywall()
        onNavigateToPremium()
    }

    Scaffold(
        topBar = {
            TopAppBar(
                title = {
                    Text(
                        text = stringResource(R.string.custom_drink_editor_title),
                        fontWeight = FontWeight.Bold,
                        fontSize = 18.sp
                    )
                },
                navigationIcon = {
                    IconButton(onClick = onNavigateBack) {
                        Icon(
                            imageVector = Icons.AutoMirrored.Filled.ArrowBack,
                            contentDescription = stringResource(R.string.common_back)
                        )
                    }
                },
                actions = {
                    TextButton(
                        onClick = {
                            if (name.isNotBlank()) {
                                viewModel.addCustomDrink(
                                    name = name,
                                    icon = selectedIcon,
                                    category = selectedCategory.id,
                                    hydrationFactor = hydrationCoefficient,
                                    onSuccess = onNavigateBack
                                )
                            }
                        },
                        enabled = name.isNotBlank() && !uiState.isSaving
                    ) {
                        Text(
                            text = stringResource(R.string.btn_save),
                            fontWeight = FontWeight.Bold,
                            color = if (name.isNotBlank()) PaddyGreen else Color.Gray
                        )
                    }
                },
                colors = TopAppBarDefaults.topAppBarColors(
                    containerColor = MaterialTheme.colorScheme.background
                )
            )
        },
        containerColor = MaterialTheme.colorScheme.background,
        modifier = modifier
    ) { innerPadding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 18.dp, vertical = 16.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            // Section 1: Drink Name & Category
            Card(
                shape = RoundedCornerShape(16.dp),
                colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface),
                modifier = Modifier.fillMaxWidth()
            ) {
                Column(modifier = Modifier.padding(16.dp)) {
                    Text(
                        text = stringResource(R.string.custom_drink_name_label),
                        style = MaterialTheme.typography.labelLarge,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                    Spacer(modifier = Modifier.height(8.dp))
                    OutlinedTextField(
                        value = name,
                        onValueChange = { name = it },
                        placeholder = { Text(stringResource(R.string.custom_drink_name_placeholder)) },
                        singleLine = true,
                        modifier = Modifier.fillMaxWidth()
                    )

                    Spacer(modifier = Modifier.height(16.dp))
                    Text(
                        text = stringResource(R.string.custom_drink_category_label),
                        style = MaterialTheme.typography.labelLarge,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                    Spacer(modifier = Modifier.height(8.dp))
                    LazyRow(
                        horizontalArrangement = Arrangement.spacedBy(8.dp),
                        contentPadding = PaddingValues(horizontal = 2.dp)
                    ) {
                        items(availableCategories) { cat ->
                            val isSelected = cat == selectedCategory
                            FilterChip(
                                selected = isSelected,
                                onClick = { selectedCategory = cat },
                                label = { Text(stringResource(cat.nameRes)) },
                                colors = FilterChipDefaults.filterChipColors(
                                    selectedContainerColor = AppTheme.waterBlue,
                                    selectedLabelColor = Color.White
                                )
                            )
                        }
                    }
                }
            }

            // Section 2: Icon Selection
            Card(
                shape = RoundedCornerShape(16.dp),
                colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface),
                modifier = Modifier.fillMaxWidth()
            ) {
                Column(modifier = Modifier.padding(16.dp)) {
                    Text(
                        text = stringResource(R.string.custom_drink_icon_label),
                        style = MaterialTheme.typography.labelLarge,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                    Spacer(modifier = Modifier.height(12.dp))
                    LazyRow(
                        horizontalArrangement = Arrangement.spacedBy(12.dp),
                        contentPadding = PaddingValues(horizontal = 4.dp)
                    ) {
                        items(availableIcons) { opt ->
                            val isSelected = opt.key == selectedIcon
                            Box(
                                modifier = Modifier
                                    .size(48.dp)
                                    .clip(CircleShape)
                                    .background(if (isSelected) PaddyGreen else MaterialTheme.colorScheme.surfaceVariant)
                                    .clickable { selectedIcon = opt.key },
                                contentAlignment = Alignment.Center
                            ) {
                                Icon(
                                    imageVector = opt.icon,
                                    contentDescription = opt.key,
                                    tint = if (isSelected) Color.White else MaterialTheme.colorScheme.onSurfaceVariant,
                                    modifier = Modifier.size(24.dp)
                                )
                            }
                        }
                    }
                }
            }

            // Section 3: Hydration Coefficient Slider
            Card(
                shape = RoundedCornerShape(16.dp),
                colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface),
                modifier = Modifier.fillMaxWidth()
            ) {
                Column(modifier = Modifier.padding(16.dp)) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(
                            text = stringResource(R.string.custom_drink_factor_label),
                            style = MaterialTheme.typography.labelLarge,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                        Text(
                            text = String.format("%.2f (%.0f%%)", hydrationCoefficient, hydrationCoefficient * 100),
                            fontWeight = FontWeight.Bold,
                            color = AppTheme.waterBlue,
                            fontSize = 16.sp
                        )
                    }

                    Spacer(modifier = Modifier.height(8.dp))
                    Slider(
                        value = hydrationCoefficient.toFloat(),
                        onValueChange = { hydrationCoefficient = (Math.round(it * 20.0) / 20.0) },
                        valueRange = 0.50f..1.0f,
                        steps = 9,
                        colors = SliderDefaults.colors(
                            thumbColor = AppTheme.waterBlue,
                            activeTrackColor = AppTheme.waterBlue
                        )
                    )

                    Text(
                        text = stringResource(R.string.custom_drink_factor_desc),
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                }
            }
        }
    }
}
