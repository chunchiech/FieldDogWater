package com.andy.fielddogwater

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.BackHandler
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.annotation.StringRes
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.BarChart
import androidx.compose.material.icons.filled.Eco
import androidx.compose.material.icons.filled.Pets
import androidx.compose.material.icons.filled.Settings
import androidx.compose.material.icons.filled.WaterDrop
import androidx.compose.material.icons.outlined.BarChart
import androidx.compose.material.icons.outlined.Eco
import androidx.compose.material.icons.outlined.Pets
import androidx.compose.material.icons.outlined.Settings
import androidx.compose.material.icons.outlined.WaterDrop
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.NavigationBarItemDefaults
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.andy.fielddogwater.features.dogs.DogGalleryViewModel
import com.andy.fielddogwater.features.dogs.DogsScreen
import com.andy.fielddogwater.features.fields.FieldsScreen
import com.andy.fielddogwater.features.history.HistoryScreen
import com.andy.fielddogwater.features.history.HistoryViewModel
import com.andy.fielddogwater.features.home.HomeScreen
import com.andy.fielddogwater.features.home.HomeViewModel
import com.andy.fielddogwater.features.onboarding.OnboardingScreen
import com.andy.fielddogwater.features.onboarding.OnboardingViewModel
import com.andy.fielddogwater.features.premium.PremiumScreen
import com.andy.fielddogwater.features.premium.PremiumViewModel
import com.andy.fielddogwater.features.settings.SettingsScreen
import com.andy.fielddogwater.features.statistics.StatisticsScreen
import com.andy.fielddogwater.ui.theme.AppTheme
import com.andy.fielddogwater.ui.theme.FieldDogWaterTheme

enum class MainTab(@StringRes val titleRes: Int) {
    TODAY(R.string.main_tab_today),
    FIELDS(R.string.main_tab_field),
    DOGS(R.string.main_tab_dogs),
    STATISTICS(R.string.main_tab_statistics),
    SETTINGS(R.string.main_tab_settings)
}

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()

        val app = application as FieldDogWaterApp

        setContent {
            FieldDogWaterTheme {
                val profile by app.getUserProfileUseCase().collectAsState(initial = null)
                var currentTab by remember { mutableStateOf(MainTab.TODAY) }
                var isPremiumOpen by remember { mutableStateOf(false) }
                var isHistoryOpen by remember { mutableStateOf(false) }

                // Manage native back gesture navigation
                BackHandler(enabled = isPremiumOpen || isHistoryOpen || currentTab != MainTab.TODAY) {
                    when {
                        isPremiumOpen -> isPremiumOpen = false
                        isHistoryOpen -> isHistoryOpen = false
                        currentTab != MainTab.TODAY -> currentTab = MainTab.TODAY
                    }
                }

                val showBottomNav = (profile != null && profile!!.onboardingCompleted) && !isPremiumOpen && !isHistoryOpen

                Scaffold(
                    modifier = Modifier.fillMaxSize(),
                    bottomBar = {
                        if (showBottomNav) {
                            FieldDogWaterBottomNav(
                                currentTab = currentTab,
                                onTabSelected = { currentTab = it }
                            )
                        }
                    }
                ) { innerPadding ->
                    val modifier = Modifier.padding(innerPadding)

                    if (profile == null || !profile!!.onboardingCompleted) {
                        val onboardingViewModel = remember {
                            OnboardingViewModel(app.completeOnboardingUseCase)
                        }
                        OnboardingScreen(
                            viewModel = onboardingViewModel,
                            onCompleted = {
                                // Profile flow will trigger navigation when updated
                            },
                            modifier = modifier
                        )
                    } else if (isPremiumOpen) {
                        val premiumViewModel = remember {
                            PremiumViewModel(app.billingRepository)
                        }
                        PremiumScreen(
                            viewModel = premiumViewModel,
                            onNavigateBack = { isPremiumOpen = false },
                            modifier = modifier
                        )
                    } else if (isHistoryOpen) {
                        val historyViewModel = remember {
                            HistoryViewModel(
                                getWaterHistoryUseCase = app.getWaterHistoryUseCase,
                                deleteWaterRecordUseCase = app.deleteWaterRecordUseCase
                            )
                        }
                        HistoryScreen(
                            viewModel = historyViewModel,
                            onNavigateBack = { isHistoryOpen = false },
                            modifier = modifier
                        )
                    } else {
                        when (currentTab) {
                            MainTab.TODAY -> {
                                val homeViewModel = remember {
                                    HomeViewModel(
                                        getTodayHydrationSummaryUseCase = app.getTodayHydrationSummaryUseCase,
                                        addWaterRecordUseCase = app.addWaterRecordUseCase,
                                        deleteWaterRecordUseCase = app.deleteWaterRecordUseCase,
                                        updateDailyGoalUseCase = app.updateDailyGoalUseCase,
                                        completeDailyGoalUseCase = app.completeDailyGoalUseCase,
                                        adoptEncounteredDogUseCase = app.adoptEncounteredDogUseCase,
                                        getSelectedCompanionDogUseCase = app.getSelectedCompanionDogUseCase,
                                        checkFieldAwayUseCase = app.checkFieldAwayUseCase
                                    )
                                }
                                HomeScreen(
                                    viewModel = homeViewModel,
                                    onNavigateToHistory = { isHistoryOpen = true },
                                    onNavigateToDogs = { currentTab = MainTab.DOGS },
                                    onNavigateToPremium = { isPremiumOpen = true },
                                    modifier = modifier
                                )
                            }
                            MainTab.FIELDS -> {
                                val fieldsViewModel = remember {
                                    com.andy.fielddogwater.features.fields.FieldsViewModel(
                                        getTodayHydrationSummaryUseCase = app.getTodayHydrationSummaryUseCase,
                                        getSelectedCompanionDogUseCase = app.getSelectedCompanionDogUseCase,
                                        proAccessProvider = app.proAccessProvider
                                    )
                                }
                                FieldsScreen(
                                    viewModel = fieldsViewModel,
                                    modifier = modifier,
                                    onNavigateToPremium = { isPremiumOpen = true }
                                )
                            }
                            MainTab.DOGS -> {
                                val dogGalleryViewModel = remember {
                                    DogGalleryViewModel(
                                        getDogCollectionUseCase = app.getDogCollectionUseCase,
                                        getSelectedCompanionDogUseCase = app.getSelectedCompanionDogUseCase,
                                        selectCompanionDogUseCase = app.selectCompanionDogUseCase,
                                        unlockDogUseCase = app.unlockDogUseCase,
                                        getAvailableEncounterDogUseCase = app.getAvailableEncounterDogUseCase,
                                        adoptEncounteredDogUseCase = app.adoptEncounteredDogUseCase,
                                        userProfileRepository = app.userProfileRepository
                                    )
                                }
                                DogsScreen(
                                    viewModel = dogGalleryViewModel,
                                    onNavigateBack = { currentTab = MainTab.TODAY },
                                    onNavigateToPremium = { isPremiumOpen = true },
                                    modifier = modifier
                                )
                            }
                            MainTab.STATISTICS -> {
                                val statisticsViewModel = remember {
                                    com.andy.fielddogwater.features.statistics.StatisticsViewModel(
                                        getWaterHistoryUseCase = app.getWaterHistoryUseCase,
                                        getTodayHydrationSummaryUseCase = app.getTodayHydrationSummaryUseCase,
                                        getUserProfileUseCase = app.getUserProfileUseCase,
                                        getDogCollectionUseCase = app.getDogCollectionUseCase,
                                        getSelectedCompanionDogUseCase = app.getSelectedCompanionDogUseCase,
                                        proAccessProvider = app.proAccessProvider
                                    )
                                }
                                StatisticsScreen(
                                    viewModel = statisticsViewModel,
                                    onNavigateToHistory = { isHistoryOpen = true },
                                    onNavigateToPremium = { isPremiumOpen = true },
                                    modifier = modifier
                                )
                            }
                            MainTab.SETTINGS -> {
                                val settingsViewModel = remember {
                                    com.andy.fielddogwater.features.settings.SettingsViewModel(
                                        userProfileRepository = app.userProfileRepository,
                                        updateDailyGoalUseCase = app.updateDailyGoalUseCase,
                                        waterRecordRepository = app.waterRecordRepository,
                                        billingRepository = app.billingRepository,
                                        proAccessProvider = app.proAccessProvider
                                    )
                                }
                                SettingsScreen(
                                    viewModel = settingsViewModel,
                                    onNavigateToPremium = { isPremiumOpen = true },
                                    onNavigateToHistory = { isHistoryOpen = true },
                                    onNavigateToDogs = { currentTab = MainTab.DOGS },
                                    modifier = modifier
                                )
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
fun FieldDogWaterBottomNav(
    currentTab: MainTab,
    onTabSelected: (MainTab) -> Unit,
    modifier: Modifier = Modifier
) {
    NavigationBar(
        modifier = modifier,
        containerColor = MaterialTheme.colorScheme.surface,
        tonalElevation = 6.dp
    ) {
        MainTab.entries.forEach { tab ->
            val isSelected = currentTab == tab
            NavigationBarItem(
                selected = isSelected,
                onClick = { onTabSelected(tab) },
                icon = {
                    when (tab) {
                        MainTab.TODAY -> Icon(
                            if (isSelected) Icons.Filled.WaterDrop else Icons.Outlined.WaterDrop,
                            contentDescription = stringResource(tab.titleRes)
                        )
                        MainTab.FIELDS -> Icon(
                            if (isSelected) Icons.Filled.Eco else Icons.Outlined.Eco,
                            contentDescription = stringResource(tab.titleRes)
                        )
                        MainTab.DOGS -> Icon(
                            if (isSelected) Icons.Filled.Pets else Icons.Outlined.Pets,
                            contentDescription = stringResource(tab.titleRes)
                        )
                        MainTab.STATISTICS -> Icon(
                            if (isSelected) Icons.Filled.BarChart else Icons.Outlined.BarChart,
                            contentDescription = stringResource(tab.titleRes)
                        )
                        MainTab.SETTINGS -> Icon(
                            if (isSelected) Icons.Filled.Settings else Icons.Outlined.Settings,
                            contentDescription = stringResource(tab.titleRes)
                        )
                    }
                },
                label = {
                    Text(
                        text = stringResource(tab.titleRes),
                        fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Medium
                    )
                },
                colors = NavigationBarItemDefaults.colors(
                    selectedIconColor = AppTheme.paddyGreen,
                    selectedTextColor = AppTheme.paddyGreen,
                    indicatorColor = AppTheme.freshSprout.copy(alpha = 0.22f),
                    unselectedIconColor = MaterialTheme.colorScheme.onSurfaceVariant,
                    unselectedTextColor = MaterialTheme.colorScheme.onSurfaceVariant
                )
            )
        }
    }
}
