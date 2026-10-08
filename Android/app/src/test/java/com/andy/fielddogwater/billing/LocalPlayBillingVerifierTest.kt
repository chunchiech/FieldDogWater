package com.andy.fielddogwater.billing

import com.android.billingclient.api.Purchase
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class LocalPlayBillingVerifierTest {

    private val verifier = LocalPlayBillingVerifier()

    @Test
    fun testPurchasedStateVerified() = runTest {
        val json = """
            {
                "orderId": "GPA.1234-5678",
                "packageName": "com.andy.fielddogwater",
                "productId": "com.chunchieh.fielddogwater.lifetime",
                "purchaseTime": 1700000000000,
                "purchaseState": 1,
                "purchaseToken": "sample_valid_token_123"
            }
        """.trimIndent()
        val purchase = Purchase(json, "signature")

        val result = verifier.verify(purchase)
        assertTrue(result is VerificationResult.Verified)
        val verified = (result as VerificationResult.Verified).purchase
        assertEquals("com.chunchieh.fielddogwater.lifetime", verified.products.first())
        assertEquals("sample_valid_token_123", verified.purchaseToken)
    }

    @Test
    fun testPendingStateReturnsPending() = runTest {
        val json = """
            {
                "orderId": "GPA.1234-5679",
                "packageName": "com.andy.fielddogwater",
                "productId": "com.chunchieh.fielddogwater.annual",
                "purchaseTime": 1700000000000,
                "purchaseState": 4,
                "purchaseToken": "sample_pending_token_456"
            }
        """.trimIndent()
        val purchase = Purchase(json, "signature")

        val result = verifier.verify(purchase)
        assertTrue(result is VerificationResult.Pending)
    }

    @Test
    fun testMissingTokenReturnsFailed() = runTest {
        val json = """
            {
                "orderId": "GPA.1234-5680",
                "packageName": "com.andy.fielddogwater",
                "productId": "com.chunchieh.fielddogwater.annual",
                "purchaseTime": 1700000000000,
                "purchaseState": 1,
                "purchaseToken": ""
            }
        """.trimIndent()
        val purchase = Purchase(json, "signature")

        val result = verifier.verify(purchase)
        assertTrue(result is VerificationResult.Failed)
    }
}
