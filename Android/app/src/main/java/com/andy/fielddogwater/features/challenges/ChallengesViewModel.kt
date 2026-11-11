package com.andy.fielddogwater.features.challenges

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.andy.fielddogwater.catalog.ChallengeCatalog
import com.andy.fielddogwater.data.repository.ChallengeRepository
import com.andy.fielddogwater.domain.model.Challenge
import com.andy.fielddogwater.domain.pro.ProAccessProvider
import com.andy.fielddogwater.domain.usecase.EvaluateChallengesUseCase
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

data class ChallengeUiItem(
    val challenge: Challenge,
    val currentDay: Int,
    val durationDays: Int,
    val progress: Float, // 0.0 to 1.0
    val isCompleted: Boolean,
    val isLockedByPro: Boolean
)

data class ChallengesUiState(
    val challenges: List<ChallengeUiItem> = ChallengeCatalog.allChallenges.map {
        ChallengeUiItem(it, currentDay = 0, durationDays = it.durationDays, progress = 0f, isCompleted = false, isLockedByPro = it.premiumRequired)
    },
    val isProUnlocked: Boolean = false
)

class ChallengesViewModel(
    private val challengeRepository: ChallengeRepository,
    private val evaluateChallengesUseCase: EvaluateChallengesUseCase? = null,
    private val proAccessProvider: ProAccessProvider? = null
) : ViewModel() {

    private val _uiState = MutableStateFlow(ChallengesUiState())
    val uiState: StateFlow<ChallengesUiState> = _uiState.asStateFlow()

    init {
        viewModelScope.launch {
            evaluateChallengesUseCase?.invoke()
            challengeRepository.getAllChallengeProgressFlow().collect { progressEntities ->
                val progressMap = progressEntities.associateBy { it.challengeId }
                val isPro = proAccessProvider?.isPro ?: false

                val items = ChallengeCatalog.allChallenges.map { chal ->
                    val progressEntity = progressMap[chal.id]
                    val currentDay = progressEntity?.currentDay ?: 0
                    val isCompleted = progressEntity?.isCompleted ?: false
                    val progressFloat = (currentDay.toFloat() / chal.durationDays.toFloat()).coerceIn(0f, 1f)

                    ChallengeUiItem(
                        challenge = chal,
                        currentDay = currentDay,
                        durationDays = chal.durationDays,
                        progress = progressFloat,
                        isCompleted = isCompleted,
                        isLockedByPro = chal.premiumRequired && !isPro
                    )
                }

                _uiState.value = ChallengesUiState(
                    challenges = items,
                    isProUnlocked = isPro
                )
            }
        }
    }

    fun checkChallenges() {
        viewModelScope.launch {
            evaluateChallengesUseCase?.invoke()
            refreshSync()
        }
    }

    fun refresh() {
        viewModelScope.launch {
            refreshSync()
        }
    }

    private suspend fun refreshSync() {
        val progressMap = challengeRepository.getAllChallengeProgress().associateBy { it.challengeId }
        val isPro = proAccessProvider?.isPro ?: false

        val items = ChallengeCatalog.allChallenges.map { chal ->
            val progressEntity = progressMap[chal.id]
            val currentDay = progressEntity?.currentDay ?: 0
            val isCompleted = progressEntity?.isCompleted ?: false
            val progressFloat = (currentDay.toFloat() / chal.durationDays.toFloat()).coerceIn(0f, 1f)

            ChallengeUiItem(
                challenge = chal,
                currentDay = currentDay,
                durationDays = chal.durationDays,
                progress = progressFloat,
                isCompleted = isCompleted,
                isLockedByPro = chal.premiumRequired && !isPro
            )
        }

        _uiState.value = ChallengesUiState(
            challenges = items,
            isProUnlocked = isPro
        )
    }
}
