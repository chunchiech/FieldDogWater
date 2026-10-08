package com.andy.fielddogwater.billing

import androidx.annotation.StringRes
import com.android.billingclient.api.BillingClient
import com.andy.fielddogwater.R

/**
 * Centralized Google Play Billing Product ID constants.
 * Note: These product IDs must be created and activated in Google Play Console.
 */
object BillingProductIds {
    // Official Product IDs
    const val ANNUAL_PRODUCT_ID = "com.chunchieh.fielddogwater.annual"
    const val LIFETIME_PRODUCT_ID = "com.chunchieh.fielddogwater.lifetime"

    // Product Types
    const val ANNUAL_PRODUCT_TYPE = BillingClient.ProductType.SUBS
    const val LIFETIME_PRODUCT_TYPE = BillingClient.ProductType.INAPP

    val SUBSCRIPTION_PRODUCT_IDS = listOf(ANNUAL_PRODUCT_ID)
    val INAPP_PRODUCT_IDS = listOf(LIFETIME_PRODUCT_ID)

    // Fallback pricing labels if Google Play metadata is not yet connected
    const val DEFAULT_ANNUAL_PRICE = "NT$390 / 年"
    const val DEFAULT_LIFETIME_PRICE = "NT$490 (一次購買，永久使用)"

    // Localized fallback pricing labels. Resolve these with a Context (getString)
    // so the "/ year" suffix and the lifetime purchase note follow the device
    // language. The legacy String constants above are preserved for callers
    // (e.g. PremiumViewModel) that still expect a String.
    @StringRes val DEFAULT_ANNUAL_PRICE_RES: Int = R.string.billing_price_annual_default
    @StringRes val DEFAULT_LIFETIME_PRICE_RES: Int = R.string.billing_price_lifetime_default
}
