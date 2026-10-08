package com.andy.fielddogwater.billing

import android.app.Activity
import com.andy.fielddogwater.domain.model.ProEntitlement
import kotlinx.coroutines.flow.StateFlow

interface BillingRepository {
    val entitlementFlow: StateFlow<ProEntitlement>
    val currentEntitlement: ProEntitlement
    val connectionStatusFlow: StateFlow<BillingConnectionStatus>
    val productsFlow: StateFlow<Map<String, BillingProductItem>>
    val purchaseFlowState: StateFlow<PurchaseFlowState>

    fun startConnection()
    suspend fun queryProductDetails()
    suspend fun queryExistingPurchases()
    fun launchBillingFlow(activity: Activity, productId: String)
    suspend fun restorePurchases(): Boolean
    fun resetPurchaseFlowState()
    fun endConnection()
}
