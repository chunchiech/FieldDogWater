package com.andy.fielddogwater.billing

import android.content.Context

/**
 * Convenience entry point / factory for Billing services.
 */
class BillingManager(
    private val context: Context,
    val repository: BillingRepository = PlayBillingRepository(context)
) {
    fun startConnection() = repository.startConnection()
    fun endConnection() = repository.endConnection()
}
