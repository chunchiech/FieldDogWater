package com.andy.fielddogwater.features.history

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.andy.fielddogwater.data.local.entity.WaterRecordEntity
import com.andy.fielddogwater.domain.usecase.DeleteWaterRecordUseCase
import com.andy.fielddogwater.domain.usecase.GetWaterHistoryUseCase
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

class HistoryViewModel(
    private val getWaterHistoryUseCase: GetWaterHistoryUseCase,
    private val deleteWaterRecordUseCase: DeleteWaterRecordUseCase
) : ViewModel() {

    val historyRecords: StateFlow<List<WaterRecordEntity>> = getWaterHistoryUseCase()
        .stateIn(
            scope = viewModelScope,
            started = SharingStarted.WhileSubscribed(5000),
            initialValue = emptyList()
        )

    fun deleteRecord(id: String) {
        viewModelScope.launch {
            deleteWaterRecordUseCase(id)
        }
    }
}
