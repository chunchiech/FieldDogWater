package com.andy.fielddogwater.billing

import android.app.Activity
import com.android.billingclient.api.Purchase
import com.andy.fielddogwater.domain.model.ProEntitlement
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class BillingRepositoryTest {

    private lateinit var fakeBillingRepository: FakeBillingRepository
    private lateinit var activity: Activity

    @Before
    fun setUp() {
        fakeBillingRepository = FakeBillingRepository()
        activity = Robolectric.buildActivity(Activity::class.java).setup().get()
    }

    @Test
    fun testInitialFreeState() {
        val entitlement = fakeBillingRepository.currentEntitlement
        assertFalse(entitlement.isPremium)
        assertFalse(entitlement.lifetimePurchased)
        assertFalse(entitlement.annualActive)
        assertNull(entitlement.sourceProductId)
        assertFalse(entitlement.isPending)
    }

    @Test
    fun testProductQuerySuccess() {
        val products = fakeBillingRepository.productsFlow.value
        assertEquals(2, products.size)
        assertTrue(products.containsKey(BillingProductIds.ANNUAL_PRODUCT_ID))
        assertTrue(products.containsKey(BillingProductIds.LIFETIME_PRODUCT_ID))

        val annual = products[BillingProductIds.ANNUAL_PRODUCT_ID]
        assertNotNull(annual)
        assertEquals(BillingProductIds.ANNUAL_PRODUCT_TYPE, annual!!.productType)
        assertTrue(annual.formattedPrice.contains("390"))

        val lifetime = products[BillingProductIds.LIFETIME_PRODUCT_ID]
        assertNotNull(lifetime)
        assertEquals(BillingProductIds.LIFETIME_PRODUCT_TYPE, lifetime!!.productType)
        assertTrue(lifetime.formattedPrice.contains("490"))
    }

    @Test
    fun testProductQueryFailure() {
        fakeBillingRepository.simulateProductQueryFailure()
        val products = fakeBillingRepository.productsFlow.value
        assertTrue(products.isEmpty())
    }

    @Test
    fun testLifetimePurchaseSuccess() {
        fakeBillingRepository.nextPurchaseResult = PurchaseFlowState.Success(BillingProductIds.LIFETIME_PRODUCT_ID)
        fakeBillingRepository.launchBillingFlow(activity, BillingProductIds.LIFETIME_PRODUCT_ID)

        val entitlement = fakeBillingRepository.currentEntitlement
        assertTrue("Lifetime purchase must activate isPremium", entitlement.isPremium)
        assertTrue("lifetimePurchased must be true", entitlement.lifetimePurchased)
        assertFalse("annualActive should remain false", entitlement.annualActive)
        assertEquals(BillingProductIds.LIFETIME_PRODUCT_ID, entitlement.sourceProductId)
        assertEquals(1, fakeBillingRepository.acknowledgeCallCount)
    }

    @Test
    fun testAnnualPurchaseSuccess() {
        fakeBillingRepository.nextPurchaseResult = PurchaseFlowState.Success(BillingProductIds.ANNUAL_PRODUCT_ID)
        fakeBillingRepository.launchBillingFlow(activity, BillingProductIds.ANNUAL_PRODUCT_ID)

        val entitlement = fakeBillingRepository.currentEntitlement
        assertTrue("Annual purchase must activate isPremium", entitlement.isPremium)
        assertTrue("annualActive must be true", entitlement.annualActive)
        assertFalse("lifetimePurchased should remain false", entitlement.lifetimePurchased)
        assertEquals(BillingProductIds.ANNUAL_PRODUCT_ID, entitlement.sourceProductId)
        assertEquals(1, fakeBillingRepository.acknowledgeCallCount)
    }

    @Test
    fun testPurchasePendingDoesNotGrantPremium() {
        fakeBillingRepository.nextPurchaseResult = PurchaseFlowState.Pending(BillingProductIds.LIFETIME_PRODUCT_ID)
        fakeBillingRepository.launchBillingFlow(activity, BillingProductIds.LIFETIME_PRODUCT_ID)

        val entitlement = fakeBillingRepository.currentEntitlement
        assertFalse("Pending purchase must NEVER grant isPremium", entitlement.isPremium)
        assertTrue("isPending must be flagged", entitlement.isPending)
        assertEquals("Pending purchase must not be acknowledged", 0, fakeBillingRepository.acknowledgeCallCount)
    }

    @Test
    fun testPurchaseCancelledDoesNotGrantPremium() {
        fakeBillingRepository.nextPurchaseResult = PurchaseFlowState.Cancelled
        fakeBillingRepository.launchBillingFlow(activity, BillingProductIds.LIFETIME_PRODUCT_ID)

        val entitlement = fakeBillingRepository.currentEntitlement
        assertFalse(entitlement.isPremium)
        assertEquals(PurchaseFlowState.Cancelled, fakeBillingRepository.purchaseFlowState.value)
        assertEquals(0, fakeBillingRepository.acknowledgeCallCount)
    }

    @Test
    fun testPurchaseFailedDoesNotGrantPremium() {
        fakeBillingRepository.nextPurchaseResult = PurchaseFlowState.Error("Billing unavailable")
        fakeBillingRepository.launchBillingFlow(activity, BillingProductIds.LIFETIME_PRODUCT_ID)

        val entitlement = fakeBillingRepository.currentEntitlement
        assertFalse(entitlement.isPremium)
        assertTrue(fakeBillingRepository.purchaseFlowState.value is PurchaseFlowState.Error)
        assertEquals(0, fakeBillingRepository.acknowledgeCallCount)
    }

    @Test
    fun testAnnualExpiryRevokesPremium() {
        // Activate Annual
        fakeBillingRepository.nextPurchaseResult = PurchaseFlowState.Success(BillingProductIds.ANNUAL_PRODUCT_ID)
        fakeBillingRepository.launchBillingFlow(activity, BillingProductIds.ANNUAL_PRODUCT_ID)
        assertTrue(fakeBillingRepository.currentEntitlement.isPremium)

        // Annual expires
        fakeBillingRepository.simulateAnnualExpiry()
        val expired = fakeBillingRepository.currentEntitlement
        assertFalse("Expired subscription must revoke isPremium", expired.isPremium)
        assertFalse("annualActive must be false", expired.annualActive)
    }

    @Test
    fun testAnnualCancelledButStillActiveRetainsPremium() {
        val futureExpiry = System.currentTimeMillis() + 86400000L // 1 day in future
        val activeCancelled = ProEntitlement.compute(
            lifetimePurchased = false,
            annualActive = true,
            annualExpiryTimestamp = futureExpiry
        )
        assertTrue("Cancelled but unexpired subscription remains active", activeCancelled.isPremium)
        assertTrue(activeCancelled.annualActive)
    }

    @Test
    fun testLifetimePrecedenceOverAnnualExpiry() {
        // User has both Lifetime and Annual
        fakeBillingRepository.simulateLifetimeAndAnnual()
        val both = fakeBillingRepository.currentEntitlement
        assertTrue(both.isPremium)
        assertTrue(both.lifetimePurchased)
        assertTrue(both.annualActive)
        assertEquals(BillingProductIds.LIFETIME_PRODUCT_ID, both.sourceProductId)

        // Now annual expires
        fakeBillingRepository.simulateAnnualExpiry()
        val afterExpiry = fakeBillingRepository.currentEntitlement
        assertTrue("Lifetime must take precedence and keep isPremium active", afterExpiry.isPremium)
        assertTrue(afterExpiry.lifetimePurchased)
        assertFalse(afterExpiry.annualActive)
    }

    @Test
    fun testRestorePurchases() = runTest {
        val restored = fakeBillingRepository.restorePurchases()
        assertTrue(restored)
        assertEquals(1, fakeBillingRepository.restoreCallCount)
    }

    @Test
    fun testBillingDisconnect() {
        fakeBillingRepository.simulateDisconnect()
        assertEquals(BillingConnectionStatus.DISCONNECTED, fakeBillingRepository.connectionStatusFlow.value)
    }
}
