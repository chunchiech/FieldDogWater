package com.andy.fielddogwater.domain.model

import com.andy.fielddogwater.billing.BillingProductIds

/**
 * Single source of truth for PRO Entitlement in FieldDogWater.
 * PRO is an in-memory runtime entitlement and NEVER modifies or inflates
 * the permanent Room unlocked_dogs database.
 */
data class ProEntitlement(
    val isPremium: Boolean = false,
    val lifetimePurchased: Boolean = false,
    val annualActive: Boolean = false,
    val annualExpiryTimestamp: Long? = null,
    val sourceProductId: String? = null,
    val isPending: Boolean = false
) {
    companion object {
        val FREE = ProEntitlement(
            isPremium = false,
            lifetimePurchased = false,
            annualActive = false,
            annualExpiryTimestamp = null,
            sourceProductId = null,
            isPending = false
        )

        /**
         * Reconciles entitlement state following official rules:
         * 1. Lifetime purchase takes absolute precedence (permanent, no expiry).
         * 2. Annual subscription is active if valid and not expired.
         * 3. If Lifetime purchased and Annual active, Lifetime takes priority.
         * 4. Pending payment flags indicate transaction in progress (do NOT grant PRO).
         */
        fun compute(
            lifetimePurchased: Boolean,
            annualActive: Boolean,
            annualExpiryTimestamp: Long? = null,
            isPending: Boolean = false,
            now: Long = System.currentTimeMillis()
        ): ProEntitlement {
            val isAnnualValid = annualActive && (annualExpiryTimestamp == null || annualExpiryTimestamp > now)
            val isPremium = lifetimePurchased || isAnnualValid

            val source = when {
                lifetimePurchased -> BillingProductIds.LIFETIME_PRODUCT_ID
                isAnnualValid -> BillingProductIds.ANNUAL_PRODUCT_ID
                else -> null
            }

            return ProEntitlement(
                isPremium = isPremium,
                lifetimePurchased = lifetimePurchased,
                annualActive = isAnnualValid,
                annualExpiryTimestamp = annualExpiryTimestamp,
                sourceProductId = source,
                isPending = isPending
            )
        }
    }
}
