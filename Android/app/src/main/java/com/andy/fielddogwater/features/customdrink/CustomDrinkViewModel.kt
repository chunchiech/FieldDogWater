package com.andy.fielddogwater.features.customdrink

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.andy.fielddogwater.data.local.entity.CustomDrinkEntity
import com.andy.fielddogwater.domain.pro.ProAccessProvider
import com.andy.fielddogwater.domain.usecase.ManageCustomDrinksUseCase
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

data class CustomDrinkUiState(
    val customDrinks: List<CustomDrinkEntity> = emptyList(),
    val isPro: Boolean = false,
    val isSaving: Boolean = false,
    val errorMessage: String? = null,
    val showPaywall: Boolean = false
)

class CustomDrinkViewModel(
    private val manageCustomDrinksUseCase: ManageCustomDrinksUseCase,
    private val proAccessProvider: ProAccessProvider? = null
) : ViewModel() {

    private val _uiState = MutableStateFlow(CustomDrinkUiState())
    val uiState: StateFlow<CustomDrinkUiState> = _uiState.asStateFlow()

    init {
        val isPro = proAccessProvider?.isPro ?: false
        _uiState.value = _uiState.value.copy(isPro = isPro)

        viewModelScope.launch {
            manageCustomDrinksUseCase.allCustomDrinksFlow.collect { drinks ->
                val currentPro = proAccessProvider?.isPro ?: false
                _uiState.value = _uiState.value.copy(
                    customDrinks = drinks,
                    isPro = currentPro
                )
            }
        }
    }

    fun addCustomDrink(
        name: String,
        icon: String = "cup.and.saucer.fill",
        category: String = "Tea",
        hydrationFactor: Double = 0.95,
        onSuccess: () -> Unit = {}
    ) {
        val isPro = proAccessProvider?.isPro ?: false
        if (!isPro) {
            _uiState.value = _uiState.value.copy(showPaywall = true)
            return
        }

        viewModelScope.launch {
            _uiState.value = _uiState.value.copy(isSaving = true, errorMessage = null)
            val result = manageCustomDrinksUseCase.addCustomDrink(
                name = name,
                icon = icon,
                category = category,
                hydrationFactor = hydrationFactor
            )

            result.fold(
                onSuccess = {
                    val updatedList = manageCustomDrinksUseCase.getAllCustomDrinks()
                    _uiState.value = _uiState.value.copy(
                        isSaving = false,
                        customDrinks = updatedList
                    )
                    onSuccess()
                },
                onFailure = { error ->
                    _uiState.value = _uiState.value.copy(
                        isSaving = false,
                        errorMessage = error.localizedMessage ?: "Failed to add custom drink"
                    )
                }
            )
        }
    }

    fun updateCustomDrink(
        id: String,
        name: String,
        icon: String,
        category: String,
        hydrationFactor: Double,
        onSuccess: () -> Unit = {}
    ) {
        viewModelScope.launch {
            _uiState.value = _uiState.value.copy(isSaving = true, errorMessage = null)
            val result = manageCustomDrinksUseCase.updateCustomDrink(
                id = id,
                name = name,
                icon = icon,
                category = category,
                hydrationFactor = hydrationFactor
            )

            result.fold(
                onSuccess = {
                    val updatedList = manageCustomDrinksUseCase.getAllCustomDrinks()
                    _uiState.value = _uiState.value.copy(
                        isSaving = false,
                        customDrinks = updatedList
                    )
                    onSuccess()
                },
                onFailure = { error ->
                    _uiState.value = _uiState.value.copy(
                        isSaving = false,
                        errorMessage = error.localizedMessage ?: "Failed to update custom drink"
                    )
                }
            )
        }
    }

    fun deleteCustomDrink(id: String) {
        viewModelScope.launch {
            manageCustomDrinksUseCase.deleteCustomDrink(id)
            val updatedList = manageCustomDrinksUseCase.getAllCustomDrinks()
            _uiState.value = _uiState.value.copy(customDrinks = updatedList)
        }
    }

    fun dismissPaywall() {
        _uiState.value = _uiState.value.copy(showPaywall = false)
    }

    fun clearError() {
        _uiState.value = _uiState.value.copy(errorMessage = null)
    }
}
