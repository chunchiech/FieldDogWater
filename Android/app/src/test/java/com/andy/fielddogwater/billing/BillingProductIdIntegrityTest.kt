package com.andy.fielddogwater.billing

import com.android.billingclient.api.BillingClient
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class BillingProductIdIntegrityTest {

    @Test
    fun testOfficialProductIds() {
        assertEquals(
            "Annual Product ID must match official specification",
            "com.chunchieh.fielddogwater.annual",
            BillingProductIds.ANNUAL_PRODUCT_ID
        )
        assertEquals(
            "Lifetime Product ID must match official specification",
            "com.chunchieh.fielddogwater.lifetime",
            BillingProductIds.LIFETIME_PRODUCT_ID
        )
    }

    @Test
    fun testOfficialProductTypes() {
        assertEquals(
            "Annual product must be SUBS type",
            BillingClient.ProductType.SUBS,
            BillingProductIds.ANNUAL_PRODUCT_TYPE
        )
        assertEquals(
            "Lifetime product must be INAPP type",
            BillingClient.ProductType.INAPP,
            BillingProductIds.LIFETIME_PRODUCT_TYPE
        )
    }

    @Test
    fun testNoLegacyOrIncorrectProductIds() {
        val allIds = listOf(
            BillingProductIds.ANNUAL_PRODUCT_ID,
            BillingProductIds.LIFETIME_PRODUCT_ID
        )

        assertFalse(allIds.contains("com.fielddogwater.premium.lifetime"))
        assertFalse(allIds.contains("com.fielddogwater.premium.yearly"))
        assertFalse(allIds.contains("monthly"))
        assertFalse(allIds.contains("com.chunchieh.fielddogwater.monthly"))
    }

    @Test
    fun testPricingStringsDefined() {
        assertTrue(BillingProductIds.DEFAULT_ANNUAL_PRICE.contains("390"))
        assertTrue(BillingProductIds.DEFAULT_LIFETIME_PRICE.contains("490"))
    }
}
