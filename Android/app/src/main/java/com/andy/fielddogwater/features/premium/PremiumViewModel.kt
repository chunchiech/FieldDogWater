package com.andy.fielddogwater.features.premium

import android.app.Activity
import android.util.Log
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.andy.fielddogwater.billing.BILLING_LOG_TAG
import com.andy.fielddogwater.billing.BillingConnectionStatus
import com.andy.fielddogwater.billing.BillingProductIds
import com.andy.fielddogwater.billing.BillingRepository
import com.andy.fielddogwater.billing.PurchaseFlowState
import com.andy.fielddogwater.catalog.DogCatalog
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.launch

data class PremiumUiState(
    val isPremium: Boolean = false,
    val isLifetime: Boolean = false,
    val isAnnual: Boolean = false,
    val isPending: Boolean = false,
    // Blank until Google Play returns live product metadata; the UI then falls
    // back to the localised price resources (so English never shows zh copy).
    val annualPrice: String = "",
    val lifetimePrice: String = "",
    // Unknown until the repository reports the real BillingClient state. This used
    // to default to CONNECTED, which made the paywall render a live "buy" button
    // before Google Play was actually reachable.
    val connectionStatus: BillingConnectionStatus = BillingConnectionStatus.DISCONNECTED,
    val purchaseFlowState: PurchaseFlowState = PurchaseFlowState.Idle,
    /**
     * Product IDs whose ProductDetails Google Play actually returned. Empty means the
     * catalog is unavailable and [BillingRepository.launchBillingFlow] cannot start a
     * purchase, so the paywall must say so instead of doing nothing on tap.
     */
    val loadedProductIds: Set<String> = emptySet(),
    val totalRuralDogsCount: Int = DogCatalog.ruralDogs.size
)

class PremiumViewModel(
    private val billingRepository: BillingRepository
) : ViewModel() {

    private val _uiState = MutableStateFlow(PremiumUiState())
    val uiState: StateFlow<PremiumUiState> = _uiState.asStateFlow()

    init {
        viewModelScope.launch {
            combine(
                billingRepository.entitlementFlow,
                billingRepository.productsFlow,
                billingRepository.connectionStatusFlow,
                billingRepository.purchaseFlowState
            ) { entitlement, products, connection, flowState ->
                val annualProduct = products[BillingProductIds.ANNUAL_PRODUCT_ID]
                val lifetimeProduct = products[BillingProductIds.LIFETIME_PRODUCT_ID]

                PremiumUiState(
                    isPremium = entitlement.isPremium,
                    isLifetime = entitlement.lifetimePurchased,
                    isAnnual = entitlement.annualActive,
                    isPending = entitlement.isPending,
                    annualPrice = annualProduct?.formattedPrice ?: "",
                    lifetimePrice = lifetimeProduct?.formattedPrice ?: "",
                    connectionStatus = connection,
                    purchaseFlowState = flowState,
                    loadedProductIds = products.keys.toSet(),
                    totalRuralDogsCount = DogCatalog.ruralDogs.size
                )
            }.collect { newState ->
                _uiState.value = newState
            }
        }
    }

    /**
     * Called once when the paywall becomes visible (see `PremiumScreen`).
     *
     * The repository only queries Play for products inside the `startConnection()`
     * setup callback, so a single empty answer left the paywall unpurchasable for the
     * whole app session with no way to recover. Re-querying here keeps the button's
     * state current at the moment the user taps it and emits the `[PAYWALL]` trace.
     */
    fun onPaywallOpened() {
        val state = _uiState.value
        Log.d(
            BILLING_LOG_TAG,
            "[PAYWALL] opened (connection=${state.connectionStatus}, " +
                "loadedProducts=${state.loadedProductIds.ifEmpty { "[] - ProductDetails EMPTY" }}, " +
                "isPremium=${state.isPremium}, isPending=${state.isPending})"
        )
        if (state.connectionStatus == BillingConnectionStatus.CONNECTED) {
            viewModelScope.launch {
                Log.d(BILLING_LOG_TAG, "[PAYWALL] re-querying product details on open")
                billingRepository.queryProductDetails()
            }
        }
    }

    fun purchaseAnnual(activity: Activity) =
        startPurchaseFlow(activity, BillingProductIds.ANNUAL_PRODUCT_ID)

    fun purchaseLifetime(activity: Activity) =
        startPurchaseFlow(activity, BillingProductIds.LIFETIME_PRODUCT_ID)

    private fun startPurchaseFlow(activity: Activity, productId: String) {
        val state = _uiState.value
        Log.d(BILLING_LOG_TAG, "[PURCHASE] product id = $productId")
        Log.d(BILLING_LOG_TAG, "[PURCHASE] billing connected = ${state.connectionStatus}")
        Log.d(
            BILLING_LOG_TAG,
            "[PURCHASE] product details loaded = ${productId in state.loadedProductIds} " +
                "(loaded=${state.loadedProductIds.ifEmpty { "[] - ProductDetails EMPTY" }})"
        )
        billingRepository.launchBillingFlow(activity, productId)
    }

    fun restorePurchases() {
        viewModelScope.launch {
            Log.d(BILLING_LOG_TAG, "[PURCHASE] restore purchases requested")
            billingRepository.restorePurchases()
        }
    }

    fun resetFlowState() {
        billingRepository.resetPurchaseFlowState()
    }
}
