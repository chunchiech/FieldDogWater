package com.andy.fielddogwater.billing

import android.app.Activity
import androidx.annotation.StringRes
import com.andy.fielddogwater.R
import com.andy.fielddogwater.domain.model.ProEntitlement
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

class FakeBillingRepository(
    initialEntitlement: ProEntitlement = ProEntitlement.FREE
) : BillingRepository {

    private val _entitlementFlow = MutableStateFlow(initialEntitlement)
    override val entitlementFlow: StateFlow<ProEntitlement> = _entitlementFlow.asStateFlow()
    override val currentEntitlement: ProEntitlement get() = _entitlementFlow.value

    private val _connectionStatusFlow = MutableStateFlow(BillingConnectionStatus.CONNECTED)
    override val connectionStatusFlow: StateFlow<BillingConnectionStatus> = _connectionStatusFlow.asStateFlow()

    private val _productsFlow = MutableStateFlow<Map<String, BillingProductItem>>(
        mapOf(
            BillingProductIds.ANNUAL_PRODUCT_ID to BillingProductItem(
                productId = BillingProductIds.ANNUAL_PRODUCT_ID,
                productType = BillingProductIds.ANNUAL_PRODUCT_TYPE,
                title = "FieldDog PRO (Annual Subscription)",
                description = "Unlock all 105 field dogs. Auto-renews yearly.",
                formattedPrice = "NT$390 / year"
            ),
            BillingProductIds.LIFETIME_PRODUCT_ID to BillingProductItem(
                productId = BillingProductIds.LIFETIME_PRODUCT_ID,
                productType = BillingProductIds.LIFETIME_PRODUCT_TYPE,
                title = "FieldDog PRO (Lifetime)",
                description = "One-time purchase. Permanently unlock all 105 field dogs.",
                formattedPrice = "NT$490 (one-time purchase, permanent access)"
            )
        )
    )
    override val productsFlow: StateFlow<Map<String, BillingProductItem>> = _productsFlow.asStateFlow()

    private val _purchaseFlowState = MutableStateFlow<PurchaseFlowState>(PurchaseFlowState.Idle)
    override val purchaseFlowState: StateFlow<PurchaseFlowState> = _purchaseFlowState.asStateFlow()

    var acknowledgeCallCount = 0
        private set
    var restoreCallCount = 0
        private set
    var nextPurchaseResult: PurchaseFlowState? = null

    override fun startConnection() {
        _connectionStatusFlow.value = BillingConnectionStatus.CONNECTED
    }

    override suspend fun queryProductDetails() {
        // Keeps or resets products
    }

    override suspend fun queryExistingPurchases() {
        // In fake, current entitlement is preserved
    }

    override fun launchBillingFlow(activity: Activity, productId: String) {
        val result = nextPurchaseResult ?: PurchaseFlowState.Success(productId)
        _purchaseFlowState.value = result

        when (result) {
            is PurchaseFlowState.Success -> {
                acknowledgeCallCount++
                if (productId == BillingProductIds.LIFETIME_PRODUCT_ID) {
                    _entitlementFlow.value = ProEntitlement.compute(
                        lifetimePurchased = true,
                        annualActive = _entitlementFlow.value.annualActive
                    )
                } else if (productId == BillingProductIds.ANNUAL_PRODUCT_ID) {
                    _entitlementFlow.value = ProEntitlement.compute(
                        lifetimePurchased = _entitlementFlow.value.lifetimePurchased,
                        annualActive = true
                    )
                }
            }
            is PurchaseFlowState.Pending -> {
                _entitlementFlow.value = _entitlementFlow.value.copy(isPending = true)
            }
            is PurchaseFlowState.Cancelled -> {
                // Do nothing to entitlement
            }
            is PurchaseFlowState.Error -> {
                // Do nothing to entitlement
            }
            else -> {}
        }
    }

    override suspend fun restorePurchases(): Boolean {
        restoreCallCount++
        return true
    }

    override fun resetPurchaseFlowState() {
        _purchaseFlowState.value = PurchaseFlowState.Idle
    }

    override fun endConnection() {
        _connectionStatusFlow.value = BillingConnectionStatus.DISCONNECTED
    }

    // Test simulation helpers
    fun simulateProductQueryFailure() {
        _productsFlow.value = emptyMap()
    }

    fun simulateDisconnect() {
        _connectionStatusFlow.value = BillingConnectionStatus.DISCONNECTED
    }

    fun simulateAnnualExpiry() {
        _entitlementFlow.value = ProEntitlement.compute(
            lifetimePurchased = _entitlementFlow.value.lifetimePurchased,
            annualActive = false
        )
    }

    fun simulateLifetimeAndAnnual() {
        _entitlementFlow.value = ProEntitlement.compute(
            lifetimePurchased = true,
            annualActive = true
        )
    }

    fun simulateDirectEntitlement(entitlement: ProEntitlement) {
        _entitlementFlow.value = entitlement
    }

    companion object {
        /**
         * Localized resource ids for the fake product listing copy. This fake
         * repository is Context-free and its BillingProductItem values are Strings
         * (owned by BillingModels.kt), so the String fallbacks in productsFlow are
         * preserved for the existing String-based API; these ids are exposed so a
         * UI/caller can render the same copy localized.
         */
        @StringRes val ANNUAL_TITLE_RES: Int = R.string.billing_plan_annual_title
        @StringRes val ANNUAL_DESCRIPTION_RES: Int = R.string.billing_plan_annual_description
        @StringRes val LIFETIME_TITLE_RES: Int = R.string.billing_plan_lifetime_title
        @StringRes val LIFETIME_DESCRIPTION_RES: Int = R.string.billing_plan_lifetime_description
        @StringRes val ANNUAL_PRICE_RES: Int = R.string.billing_price_annual_default
    }
}
