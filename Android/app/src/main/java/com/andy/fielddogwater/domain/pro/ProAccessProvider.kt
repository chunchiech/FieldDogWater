package com.andy.fielddogwater.domain.pro

import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow

interface ProAccessProvider {
    val isProFlow: Flow<Boolean>
    val isPro: Boolean
}

class SimpleProAccessProvider(initialPro: Boolean = false) : ProAccessProvider {
    private val _isProFlow = MutableStateFlow(initialPro)
    override val isProFlow: Flow<Boolean> = _isProFlow.asStateFlow()
    override val isPro: Boolean get() = _isProFlow.value

    fun setPro(enabled: Boolean) {
        _isProFlow.value = enabled
    }
}
