package com.andy.fielddogwater.billing

import android.app.Activity
import android.content.Context
import com.android.billingclient.api.AcknowledgePurchaseParams
import com.android.billingclient.api.BillingClient
import com.android.billingclient.api.BillingClientStateListener
import com.android.billingclient.api.BillingFlowParams
import com.android.billingclient.api.BillingResult
import com.android.billingclient.api.PendingPurchasesParams
import com.android.billingclient.api.ProductDetails
import com.android.billingclient.api.Purchase
import com.android.billingclient.api.PurchasesUpdatedListener
import com.android.billingclient.api.QueryProductDetailsParams
import com.android.billingclient.api.QueryPurchasesParams
import com.andy.fielddogwater.R
import com.andy.fielddogwater.domain.model.ProEntitlement
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlinx.coroutines.withContext
import kotlin.coroutines.resume

/**
 * Production implementation of BillingRepository using Google Play BillingClient.
 */
class PlayBillingRepository(
    private val context: Context,
    private val verifier: PurchaseVerifier = LocalPlayBillingVerifier(),
    private val coroutineScope: CoroutineScope = CoroutineScope(SupervisorJob() + Dispatchers.IO)
) : BillingRepository, PurchasesUpdatedListener {

    private val _entitlementFlow = MutableStateFlow(ProEntitlement.FREE)
    override val entitlementFlow: StateFlow<ProEntitlement> = _entitlementFlow.asStateFlow()
    override val currentEntitlement: ProEntitlement get() = _entitlementFlow.value

    private val _connectionStatusFlow = MutableStateFlow(BillingConnectionStatus.DISCONNECTED)
    override val connectionStatusFlow: StateFlow<BillingConnectionStatus> = _connectionStatusFlow.asStateFlow()

    private val _productsFlow = MutableStateFlow<Map<String, BillingProductItem>>(emptyMap())
    override val productsFlow: StateFlow<Map<String, BillingProductItem>> = _productsFlow.asStateFlow()

    private val _purchaseFlowState = MutableStateFlow<PurchaseFlowState>(PurchaseFlowState.Idle)
    override val purchaseFlowState: StateFlow<PurchaseFlowState> = _purchaseFlowState.asStateFlow()

    private var billingClient: BillingClient? = null

    init {
        initializeBillingClient()
    }

    private fun initializeBillingClient() {
        billingClient = BillingClient.newBuilder(context)
            .setListener(this)
            .enablePendingPurchases(
                PendingPurchasesParams.newBuilder()
                    .enableOneTimeProducts()
                    .build()
            )
            .build()
    }

    private fun logDebug(message: String) {
        android.util.Log.d("REAL BILLING", "[REAL BILLING] $message")
    }

    /**
     * Paywall / purchase trace. Filter on the device with:
     * `adb logcat -s FDW_BILLING`
     */
    private fun logPaywall(message: String) {
        android.util.Log.d(BILLING_LOG_TAG, "[PAYWALL] $message")
    }

    private fun logPurchase(message: String) {
        android.util.Log.d(BILLING_LOG_TAG, "[PURCHASE] $message")
    }

    /** Human-readable BillingResponseCode for the purchase trace. */
    private fun responseName(code: Int): String = when (code) {
        BillingClient.BillingResponseCode.OK -> "OK"
        BillingClient.BillingResponseCode.USER_CANCELED -> "USER_CANCELED"
        BillingClient.BillingResponseCode.SERVICE_UNAVAILABLE -> "SERVICE_UNAVAILABLE"
        BillingClient.BillingResponseCode.BILLING_UNAVAILABLE -> "BILLING_UNAVAILABLE"
        BillingClient.BillingResponseCode.ITEM_UNAVAILABLE -> "ITEM_UNAVAILABLE"
        BillingClient.BillingResponseCode.DEVELOPER_ERROR -> "DEVELOPER_ERROR"
        BillingClient.BillingResponseCode.ERROR -> "ERROR"
        BillingClient.BillingResponseCode.ITEM_ALREADY_OWNED -> "ITEM_ALREADY_OWNED"
        BillingClient.BillingResponseCode.ITEM_NOT_OWNED -> "ITEM_NOT_OWNED"
        BillingClient.BillingResponseCode.NETWORK_ERROR -> "NETWORK_ERROR"
        BillingClient.BillingResponseCode.FEATURE_NOT_SUPPORTED -> "FEATURE_NOT_SUPPORTED"
        else -> "UNKNOWN($code)"
    }

    override fun startConnection() {
        val client = billingClient ?: return
        if (client.isReady) {
            _connectionStatusFlow.value = BillingConnectionStatus.CONNECTED
            logDebug("BillingClient already ready. Connection state: CONNECTED")
            return
        }

        _connectionStatusFlow.value = BillingConnectionStatus.CONNECTING
        logDebug("Starting BillingClient connection...")
        client.startConnection(object : BillingClientStateListener {
            override fun onBillingSetupFinished(billingResult: BillingResult) {
                if (billingResult.responseCode == BillingClient.BillingResponseCode.OK) {
                    _connectionStatusFlow.value = BillingConnectionStatus.CONNECTED
                    logDebug("Billing setup finished successfully. Connection state: CONNECTED")
                    coroutineScope.launch {
                        queryProductDetails()
                        queryExistingPurchases()
                    }
                } else {
                    _connectionStatusFlow.value = BillingConnectionStatus.FAILED
                    logDebug("Billing setup failed with responseCode: ${billingResult.responseCode}, message: ${billingResult.debugMessage}")
                }
            }

            override fun onBillingServiceDisconnected() {
                _connectionStatusFlow.value = BillingConnectionStatus.DISCONNECTED
                logDebug("Billing service disconnected. Connection state: DISCONNECTED")
            }
        })
    }

    override suspend fun queryProductDetails() = withContext(Dispatchers.IO) {
        val client = billingClient ?: return@withContext
        if (!client.isReady) return@withContext

        try {
            val subsProductList = listOf(
                QueryProductDetailsParams.Product.newBuilder()
                    .setProductId(BillingProductIds.ANNUAL_PRODUCT_ID)
                    .setProductType(BillingProductIds.ANNUAL_PRODUCT_TYPE)
                    .build()
            )
            val inappProductList = listOf(
                QueryProductDetailsParams.Product.newBuilder()
                    .setProductId(BillingProductIds.LIFETIME_PRODUCT_ID)
                    .setProductType(BillingProductIds.LIFETIME_PRODUCT_TYPE)
                    .build()
            )

            val subsParams = QueryProductDetailsParams.newBuilder()
                .setProductList(subsProductList)
                .build()

            val inappParams = QueryProductDetailsParams.newBuilder()
                .setProductList(inappProductList)
                .build()

            val detailsMap = _productsFlow.value.toMutableMap()

            client.queryProductDetailsAsync(subsParams) { billingResult, queryResult ->
                val subsList = queryResult.productDetailsList
                logDebug("Product query response (SUBS): responseCode=${billingResult.responseCode}, debugMessage='${billingResult.debugMessage}', count=${subsList.size}")
                if (billingResult.responseCode == BillingClient.BillingResponseCode.OK) {
                    subsList.forEach { details ->
                        val item = parseProductItem(details)
                        detailsMap[item.productId] = item
                        logProductLoaded(item)
                        logDebug("Product query result (SUBS): productId=${item.productId}, type=${item.productType}, localizedPrice=${item.formattedPrice}")
                    }
                    if (subsList.isEmpty()) {
                        logPaywall("annual product NOT loaded: Play returned OK with 0 matches for ${BillingProductIds.ANNUAL_PRODUCT_ID} (type=${BillingProductIds.ANNUAL_PRODUCT_TYPE}) - no active product for this app/account")
                    }
                } else {
                    logPaywall("annual product NOT loaded: query failed responseCode=${billingResult.responseCode}, message=${billingResult.debugMessage}")
                    logDebug("Product query failed (SUBS): responseCode=${billingResult.responseCode}, message=${billingResult.debugMessage}")
                }

                client.queryProductDetailsAsync(inappParams) { inappBillingResult, inappQueryResult ->
                    val inappList = inappQueryResult.productDetailsList
                    logDebug("Product query response (INAPP): responseCode=${inappBillingResult.responseCode}, debugMessage='${inappBillingResult.debugMessage}', count=${inappList.size}")
                    if (inappBillingResult.responseCode == BillingClient.BillingResponseCode.OK) {
                        inappList.forEach { details ->
                            val item = parseProductItem(details)
                            detailsMap[item.productId] = item
                            logProductLoaded(item)
                            logDebug("Product query result (INAPP): productId=${item.productId}, type=${item.productType}, localizedPrice=${item.formattedPrice}")
                        }
                        if (inappList.isEmpty()) {
                            logPaywall("lifetime product NOT loaded: Play returned OK with 0 matches for ${BillingProductIds.LIFETIME_PRODUCT_ID} (type=${BillingProductIds.LIFETIME_PRODUCT_TYPE}) - no active product for this app/account")
                        }
                    } else {
                        logPaywall("lifetime product NOT loaded: query failed responseCode=${inappBillingResult.responseCode}, message=${inappBillingResult.debugMessage}")
                        logDebug("Product query failed (INAPP): responseCode=${inappBillingResult.responseCode}, message=${inappBillingResult.debugMessage}")
                    }
                    _productsFlow.value = detailsMap.toMap()
                    logPaywall("product query finished. loaded products = ${detailsMap.keys.ifEmpty { "[] (ProductDetails is EMPTY)" }}")
                    logDebug("Product query finished. Available products: ${detailsMap.keys}")
                }
            }
        } catch (e: Exception) {
            logDebug("Exception in queryProductDetails: ${e.message}")
        }
    }

    /** Emits the required `[PAYWALL] <plan> product loaded` trace lines. */
    private fun logProductLoaded(item: BillingProductItem) {
        val planLabel = when (item.productId) {
            BillingProductIds.ANNUAL_PRODUCT_ID -> "annual"
            BillingProductIds.LIFETIME_PRODUCT_ID -> "lifetime"
            else -> "unknown"
        }
        logPaywall("$planLabel product loaded: id=${item.productId}, type=${item.productType}, price=${item.formattedPrice}")
    }

    private fun parseProductItem(details: ProductDetails): BillingProductItem {
        val formattedPrice = when (details.productType) {
            BillingClient.ProductType.SUBS -> {
                val offerList = details.subscriptionOfferDetails.orEmpty()
                // Prefer direct paid base plan offer without any free trial phase (priceAmountMicros == 0L)
                val directPaidOffer = offerList.firstOrNull { offer ->
                    offer.pricingPhases.pricingPhaseList.none { phase -> phase.priceAmountMicros == 0L }
                } ?: offerList.firstOrNull { it.offerId == null } ?: offerList.firstOrNull()

                // Extract recurring paid price (> 0L)
                directPaidOffer?.pricingPhases?.pricingPhaseList?.firstOrNull { it.priceAmountMicros > 0L }?.formattedPrice
                    ?: directPaidOffer?.pricingPhases?.pricingPhaseList?.firstOrNull()?.formattedPrice
                    ?: BillingProductIds.DEFAULT_ANNUAL_PRICE
            }
            BillingClient.ProductType.INAPP -> {
                details.oneTimePurchaseOfferDetails?.formattedPrice
                    ?: BillingProductIds.DEFAULT_LIFETIME_PRICE
            }
            else -> ""
        }

        return BillingProductItem(
            productId = details.productId,
            productType = details.productType,
            title = details.title,
            description = details.description,
            formattedPrice = formattedPrice,
            rawProductDetails = details
        )
    }

    private suspend fun queryPurchasesForType(
        client: BillingClient,
        productType: String
    ): List<Purchase> = suspendCancellableCoroutine { continuation ->
        val params = QueryPurchasesParams.newBuilder()
            .setProductType(productType)
            .build()
        client.queryPurchasesAsync(params) { billingResult, purchases ->
            if (billingResult.responseCode == BillingClient.BillingResponseCode.OK) {
                continuation.resume(purchases)
            } else {
                logDebug("queryPurchasesAsync failed for $productType: responseCode=${billingResult.responseCode}, message=${billingResult.debugMessage}")
                continuation.resume(emptyList())
            }
        }
    }

    override suspend fun queryExistingPurchases() = withContext(Dispatchers.IO) {
        val client = billingClient ?: return@withContext
        if (!client.isReady) return@withContext

        try {
            val subsPurchases = queryPurchasesForType(client, BillingClient.ProductType.SUBS)
            val inappPurchases = queryPurchasesForType(client, BillingClient.ProductType.INAPP)
            val allPurchases = subsPurchases + inappPurchases
            reconcilePurchases(allPurchases)
        } catch (e: Exception) {
            logDebug("Exception in queryExistingPurchases: ${e.message}")
        }
    }

    private suspend fun reconcilePurchases(purchases: List<Purchase>) {
        var lifetimePurchased = false
        var annualActive = false
        var isPending = false
        logDebug("Reconciling purchases count: ${purchases.size}")

        for (purchase in purchases) {
            val tokenPresence = if (purchase.purchaseToken.isNotBlank()) "PRESENT(masked:...${purchase.purchaseToken.takeLast(4)})" else "ABSENT"
            logDebug("Processing purchase: products=${purchase.products}, state=${purchase.purchaseState}, token=$tokenPresence, isAcknowledged=${purchase.isAcknowledged}")
            when (val verification = verifier.verify(purchase)) {
                is VerificationResult.Verified -> {
                    val verifiedPurchase = verification.purchase
                    logPurchase("verified = true (products=${verifiedPurchase.products}, token=$tokenPresence, alreadyAcknowledged=${verifiedPurchase.isAcknowledged})")
                    if (verifiedPurchase.products.contains(BillingProductIds.LIFETIME_PRODUCT_ID)) {
                        lifetimePurchased = true
                    }
                    if (verifiedPurchase.products.contains(BillingProductIds.ANNUAL_PRODUCT_ID)) {
                        annualActive = true
                    }
                    // Acknowledge if needed
                    if (!verifiedPurchase.isAcknowledged) {
                        acknowledgePurchase(verifiedPurchase)
                    } else {
                        logPurchase("acknowledged = already acknowledged by Play (products=${verifiedPurchase.products})")
                    }
                }
                is VerificationResult.Pending -> {
                    isPending = true
                    logPurchase("verified = pending (products=${purchase.products}) - PRO must NOT be granted yet")
                    logDebug("Purchase marked as PENDING: products=${purchase.products}")
                }
                is VerificationResult.Failed -> {
                    logPurchase("verified = false (products=${purchase.products}, reason=${verification.reason})")
                    logDebug("Purchase verification failed: reason=${verification.reason}")
                }
            }
        }

        val updatedEntitlement = ProEntitlement.compute(
            lifetimePurchased = lifetimePurchased,
            annualActive = annualActive,
            isPending = isPending
        )
        _entitlementFlow.value = updatedEntitlement
        logDebug("Reconciled Entitlement: isPremium=${updatedEntitlement.isPremium}, lifetimePurchased=${updatedEntitlement.lifetimePurchased}, annualActive=${updatedEntitlement.annualActive}, isPending=${updatedEntitlement.isPending}, source=${updatedEntitlement.sourceProductId}")
    }

    private fun acknowledgePurchase(purchase: Purchase) {
        val client = billingClient ?: return
        if (!client.isReady) return

        val params = AcknowledgePurchaseParams.newBuilder()
            .setPurchaseToken(purchase.purchaseToken)
            .build()

        client.acknowledgePurchase(params) { billingResult ->
            logPurchase("acknowledged = ${billingResult.responseCode == BillingClient.BillingResponseCode.OK} (products=${purchase.products}, responseCode=${billingResult.responseCode}, message='${billingResult.debugMessage}')")
            logDebug("Acknowledge result for ${purchase.products}: responseCode=${billingResult.responseCode}, message=${billingResult.debugMessage}")
        }
    }

    override fun launchBillingFlow(activity: Activity, productId: String) {
        val client = billingClient
        val isConnected = client?.isReady == true
        logPurchase("launchBillingFlow($productId) billing connected = $isConnected")
        if (client == null || !client.isReady) {
            _purchaseFlowState.value = PurchaseFlowState.Error(
                context.getString(R.string.billing_error_store_not_connected)
            )
            logPurchase("launchBillingFlow result = NOT LAUNCHED (BillingClient not connected)")
            return
        }

        val productItem = _productsFlow.value[productId]
        val rawDetails = productItem?.rawProductDetails

        if (rawDetails == null) {
            _purchaseFlowState.value = PurchaseFlowState.Error(
                context.getString(R.string.billing_error_product_not_found, productId)
            )
            logPurchase("launchBillingFlow result = NOT LAUNCHED (ProductDetails missing for $productId; loaded=${_productsFlow.value.keys})")
            return
        }

        val productDetailsParamsBuilder = BillingFlowParams.ProductDetailsParams.newBuilder()
            .setProductDetails(rawDetails)

        var selectedOfferHasTrial = false
        var selectedOfferId: String? = null
        var selectedBasePlanId: String? = null

        if (rawDetails.productType == BillingClient.ProductType.SUBS) {
            val offerList = rawDetails.subscriptionOfferDetails.orEmpty()

            // Explicitly select the direct paid Annual Base Plan offer (excluding any free trial offer)
            val directPaidOffer = offerList.firstOrNull { offer ->
                offer.pricingPhases.pricingPhaseList.none { phase -> phase.priceAmountMicros == 0L }
            } ?: offerList.firstOrNull { it.offerId == null } // Base plan default offer has null offerId
              ?: offerList.firstOrNull() // Safety fallback

            val offerToken = directPaidOffer?.offerToken
            selectedOfferId = directPaidOffer?.offerId
            selectedBasePlanId = directPaidOffer?.basePlanId
            selectedOfferHasTrial = directPaidOffer?.pricingPhases?.pricingPhaseList?.any { it.priceAmountMicros == 0L } == true

            logPurchase(
                "selected subscription offer: basePlanId=$selectedBasePlanId, " +
                "offerId=$selectedOfferId, hasTrial=$selectedOfferHasTrial, " +
                "offerToken=${offerToken?.take(12)}..."
            )
            if (offerToken != null) {
                productDetailsParamsBuilder.setOfferToken(offerToken)
            }
        }

        val billingFlowParams = BillingFlowParams.newBuilder()
            .setProductDetailsParamsList(listOf(productDetailsParamsBuilder.build()))
            .build()

        _purchaseFlowState.value = PurchaseFlowState.Purchasing(productId)
        logPurchase("calling client.launchBillingFlow (type=${rawDetails.productType}, basePlanId=$selectedBasePlanId, offerId=$selectedOfferId, hasTrial=$selectedOfferHasTrial)")
        val result = client.launchBillingFlow(activity, billingFlowParams)
        logPurchase("launchBillingFlow result = responseCode ${result.responseCode} (${responseName(result.responseCode)}), debugMessage='${result.debugMessage}'")
        if (result.responseCode != BillingClient.BillingResponseCode.OK) {
            _purchaseFlowState.value = PurchaseFlowState.Error(
                result.debugMessage.ifBlank { context.getString(R.string.billing_error_launch_failed) }
            )
        }
    }

    override fun onPurchasesUpdated(billingResult: BillingResult, purchases: MutableList<Purchase>?) {
        logPurchase(
            "purchase update = responseCode ${billingResult.responseCode} (${responseName(billingResult.responseCode)}), " +
                "count=${purchases?.size ?: 0}, products=${purchases?.map { it.products }}, " +
                "states=${purchases?.map { it.purchaseState }}, debugMessage='${billingResult.debugMessage}'"
        )
        logDebug("onPurchasesUpdated callback: responseCode=${billingResult.responseCode}, count=${purchases?.size ?: 0}")
        when (billingResult.responseCode) {
            BillingClient.BillingResponseCode.OK -> {
                if (purchases.isNullOrEmpty()) {
                    _purchaseFlowState.value = PurchaseFlowState.Idle
                    return
                }

                coroutineScope.launch {
                    reconcilePurchases(purchases)
                    val firstPurchasedId = purchases.firstOrNull()?.products?.firstOrNull() ?: ""
                    if (_entitlementFlow.value.isPending) {
                        _purchaseFlowState.value = PurchaseFlowState.Pending(firstPurchasedId)
                    } else if (_entitlementFlow.value.isPremium) {
                        _purchaseFlowState.value = PurchaseFlowState.Success(firstPurchasedId)
                    }
                }
            }
            BillingClient.BillingResponseCode.USER_CANCELED -> {
                _purchaseFlowState.value = PurchaseFlowState.Cancelled
            }
            else -> {
                val errorMsg = billingResult.debugMessage.ifBlank {
                    context.getString(R.string.billing_error_purchase_incomplete, billingResult.responseCode)
                }
                _purchaseFlowState.value = PurchaseFlowState.Error(errorMsg)
            }
        }
    }

    override suspend fun restorePurchases(): Boolean = withContext(Dispatchers.IO) {
        val client = billingClient ?: return@withContext false
        if (!client.isReady) {
            startConnection()
            return@withContext false
        }

        try {
            queryExistingPurchases()
            true
        } catch (e: Exception) {
            logDebug("Exception in restorePurchases: ${e.message}")
            false
        }
    }

    override fun resetPurchaseFlowState() {
        _purchaseFlowState.value = PurchaseFlowState.Idle
    }

    override fun endConnection() {
        billingClient?.endConnection()
        _connectionStatusFlow.value = BillingConnectionStatus.DISCONNECTED
    }
}
