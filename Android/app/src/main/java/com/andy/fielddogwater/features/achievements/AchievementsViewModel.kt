package com.andy.fielddogwater.features.achievements

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.andy.fielddogwater.catalog.AchievementCatalog
import com.andy.fielddogwater.data.repository.AchievementRepository
import com.andy.fielddogwater.domain.model.Achievement
import com.andy.fielddogwater.domain.pro.ProAccessProvider
import com.andy.fielddogwater.domain.usecase.EvaluateAchievementsUseCase
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

data class AchievementUiItem(
    val achievement: Achievement,
    val isUnlocked: Boolean,
    val isLockedByPro: Boolean
)

data class AchievementsUiState(
    val pastoralAchievements: List<AchievementUiItem> = AchievementCatalog.pastoralAchievements.map {
        AchievementUiItem(it, isUnlocked = false, isLockedByPro = it.premiumRequired)
    },
    val legacyAchievements: List<AchievementUiItem> = AchievementCatalog.legacyAchievements.map {
        AchievementUiItem(it, isUnlocked = false, isLockedByPro = it.premiumRequired)
    },
    val completedPastoralCount: Int = 0,
    val totalPastoralCount: Int = 8,
    val isProUnlocked: Boolean = false
)

class AchievementsViewModel(
    private val achievementRepository: AchievementRepository,
    private val evaluateAchievementsUseCase: EvaluateAchievementsUseCase? = null,
    private val proAccessProvider: ProAccessProvider? = null
) : ViewModel() {

    private val _uiState = MutableStateFlow(AchievementsUiState())
    val uiState: StateFlow<AchievementsUiState> = _uiState.asStateFlow()

    init {
        viewModelScope.launch {
            evaluateAchievementsUseCase?.invoke()
            achievementRepository.getAllAchievementsFlow().collect { unlockedEntities ->
                val unlockedIds = unlockedEntities.map { it.achievementId }.toSet()
                val isPro = proAccessProvider?.isPro ?: false

                val pastoralItems = AchievementCatalog.pastoralAchievements.map { ach ->
                    AchievementUiItem(
                        achievement = ach,
                        isUnlocked = unlockedIds.contains(ach.id),
                        isLockedByPro = ach.premiumRequired && !isPro
                    )
                }

                val legacyItems = AchievementCatalog.legacyAchievements.map { ach ->
                    AchievementUiItem(
                        achievement = ach,
                        isUnlocked = unlockedIds.contains(ach.id),
                        isLockedByPro = ach.premiumRequired && !isPro
                    )
                }

                val completedCount = pastoralItems.count { it.isUnlocked }

                _uiState.value = AchievementsUiState(
                    pastoralAchievements = pastoralItems,
                    legacyAchievements = legacyItems,
                    completedPastoralCount = completedCount,
                    totalPastoralCount = 8,
                    isProUnlocked = isPro
                )
            }
        }
    }

    fun checkAchievements() {
        viewModelScope.launch {
            evaluateAchievementsUseCase?.invoke()
            refresh()
        }
    }

    fun refresh() {
        viewModelScope.launch {
            val unlockedIds = achievementRepository.getAllUnlockedAchievementIds().toSet()
            val isPro = proAccessProvider?.isPro ?: false

            val pastoralItems = AchievementCatalog.pastoralAchievements.map { ach ->
                AchievementUiItem(
                    achievement = ach,
                    isUnlocked = unlockedIds.contains(ach.id),
                    isLockedByPro = ach.premiumRequired && !isPro
                )
            }

            val legacyItems = AchievementCatalog.legacyAchievements.map { ach ->
                AchievementUiItem(
                    achievement = ach,
                    isUnlocked = unlockedIds.contains(ach.id),
                    isLockedByPro = ach.premiumRequired && !isPro
                )
            }

            val completedCount = pastoralItems.count { it.isUnlocked }

            _uiState.value = AchievementsUiState(
                pastoralAchievements = pastoralItems,
                legacyAchievements = legacyItems,
                completedPastoralCount = completedCount,
                totalPastoralCount = 8,
                isProUnlocked = isPro
            )
        }
    }
}
