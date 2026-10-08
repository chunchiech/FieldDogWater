package com.andy.fielddogwater.billing

import com.android.billingclient.api.ProductDetails

/**
 * Single logcat tag for the whole paywall -> purchase chain.
 * Inspect with: `adb logcat -s FDW_BILLING` (or grep for [PAYWALL] / [PURCHASE]).
 */
const val BILLING_LOG_TAG = "FDW_BILLING"

enum class BillingConnectionStatus {
    DISCONNECTED,
    CONNECTING,
    CONNECTED,
    FAILED
}

sealed interface PurchaseFlowState {
    data object Idle : PurchaseFlowState
    data class Purchasing(val productId: String) : PurchaseFlowState
    data class Success(val productId: String) : PurchaseFlowState
    data class Pending(val productId: String) : PurchaseFlowState
    data object Cancelled : PurchaseFlowState
    data class Error(val message: String) : PurchaseFlowState
}

data class BillingProductItem(
    val productId: String,
    val productType: String,
    val title: String,
    val description: String,
    val formattedPrice: String,
    val rawProductDetails: ProductDetails? = null
)
