package com.andy.fielddogwater.billing

import com.android.billingclient.api.Purchase

sealed interface VerificationResult {
    data class Verified(val purchase: Purchase) : VerificationResult
    data class Pending(val purchase: Purchase) : VerificationResult
    data class Failed(val reason: String) : VerificationResult
}

interface PurchaseVerifier {
    suspend fun verify(purchase: Purchase): VerificationResult
}

/**
 * Default local Google Play verification implementation.
 * Architecture point: Can be replaced with a secure backend server verifier in future phases
 * without modifying any domain or entitlement logic.
 */
class LocalPlayBillingVerifier : PurchaseVerifier {
    override suspend fun verify(purchase: Purchase): VerificationResult {
        return when (purchase.purchaseState) {
            Purchase.PurchaseState.PURCHASED -> {
                if (purchase.products.isNotEmpty() && purchase.purchaseToken.isNotBlank()) {
                    VerificationResult.Verified(purchase)
                } else {
                    VerificationResult.Failed("Missing products or purchaseToken in purchase")
                }
            }
            Purchase.PurchaseState.PENDING -> {
                VerificationResult.Pending(purchase)
            }
            else -> {
                VerificationResult.Failed("Unsupported purchase state: ${purchase.purchaseState}")
            }
        }
    }
}
