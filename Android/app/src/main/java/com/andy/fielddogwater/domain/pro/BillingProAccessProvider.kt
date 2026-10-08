package com.andy.fielddogwater.domain.pro

import com.andy.fielddogwater.billing.BillingRepository
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map

/**
 * Concrete ProAccessProvider backed by the single source of truth BillingRepository.
 */
class BillingProAccessProvider(
    private val billingRepository: BillingRepository
) : ProAccessProvider {

    override val isProFlow: Flow<Boolean> =
        billingRepository.entitlementFlow.map { it.isPremium }

    override val isPro: Boolean
        get() = billingRepository.currentEntitlement.isPremium
}
