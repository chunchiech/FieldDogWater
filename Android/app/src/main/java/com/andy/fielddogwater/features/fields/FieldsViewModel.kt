package com.andy.fielddogwater.features.fields

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.andy.fielddogwater.domain.model.Dog
import com.andy.fielddogwater.domain.model.FieldStage
import com.andy.fielddogwater.domain.model.HydrationSummary
import com.andy.fielddogwater.domain.pro.ProAccessProvider
import com.andy.fielddogwater.domain.usecase.GetSelectedCompanionDogUseCase
import com.andy.fielddogwater.domain.usecase.GetTodayHydrationSummaryUseCase
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.stateIn

data class FieldsUiState(
    val summary: HydrationSummary = HydrationSummary(),
    val companionDog: Dog? = null,
    val isPro: Boolean = false
) {
    /** Mirror of iOS `HydrationViewModel.currentFieldStage`. */
    val currentStage: FieldStage
        get() = FieldStage.fromProgress(summary.progress)
}

/**
 * Presentation-only view model for the Fields tab, mirroring how iOS
 * `FieldView` observes `HydrationViewModel` + `StoreKitManager`.
 *
 * It reuses the existing use cases and never writes any state: no hydration,
 * field-persistence or PRO rule is changed here.
 */
class FieldsViewModel(
    getTodayHydrationSummaryUseCase: GetTodayHydrationSummaryUseCase,
    getSelectedCompanionDogUseCase: GetSelectedCompanionDogUseCase,
    proAccessProvider: ProAccessProvider
) : ViewModel() {

    val uiState: StateFlow<FieldsUiState> = combine(
        getTodayHydrationSummaryUseCase(),
        getSelectedCompanionDogUseCase(),
        proAccessProvider.isProFlow
    ) { summary, dog, isPro ->
        FieldsUiState(summary = summary, companionDog = dog, isPro = isPro)
    }.stateIn(
        scope = viewModelScope,
        started = SharingStarted.WhileSubscribed(5000),
        initialValue = FieldsUiState()
    )
}
