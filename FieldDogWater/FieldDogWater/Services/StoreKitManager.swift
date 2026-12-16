//
//  StoreKitManager.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import Foundation
import StoreKit
import SwiftUI
import Combine

extension Notification.Name {
    public static let premiumEntitlementDidChange = Notification.Name("fielddogwater_premium_entitlement_did_change")
}

public enum StoreError: LocalizedError, Equatable {
    case failedVerification
    case productNotFound
    case userCancelled
    case pending
    case unknown
    
    public var errorDescription: String? {
        if LocaleHelper.isEnglish {
            switch self {
            case .failedVerification: return "Unable to verify transaction receipt. Please try again."
            case .productNotFound: return "Subscription product not found."
            case .userCancelled: return "Purchase was cancelled."
            case .pending: return "Purchase is pending authorization."
            case .unknown: return "An unknown error occurred. Please try again."
            }
        }
        switch self {
        case .failedVerification:
            return String(localized: "store_err_failed_verification", defaultValue: "Unable to verify transaction receipt. Please try again.")
        case .productNotFound:
            return String(localized: "store_err_product_not_found", defaultValue: "Subscription product not found.")
        case .userCancelled:
            return String(localized: "store_err_user_cancelled", defaultValue: "Purchase was cancelled.")
        case .pending:
            return String(localized: "store_err_pending", defaultValue: "Purchase is pending authorization.")
        case .unknown:
            return String(localized: "store_err_unknown", defaultValue: "An unknown error occurred. Please try again.")
        }
    }
}

public enum DuplicatePurchaseStatus: Equatable {
    case allowed
    case alreadySubscribedAnnual
    case lifetimeAlreadyUnlocked
    
    public var isBlocked: Bool {
        self != .allowed
    }
    
    public var alertTitle: String {
        if LocaleHelper.isEnglish {
            switch self {
            case .allowed:
                return ""
            case .alreadySubscribedAnnual:
                return "Already Subscribed"
            case .lifetimeAlreadyUnlocked:
                return "Lifetime Pro Already Unlocked"
            }
        }
        switch self {
        case .allowed:
            return ""
        case .alreadySubscribedAnnual:
            return String(localized: "paywall_already_subscribed_title", defaultValue: "已訂閱")
        case .lifetimeAlreadyUnlocked:
            return String(localized: "paywall_lifetime_unlocked_title", defaultValue: "終身 PRO 已解鎖")
        }
    }
    
    public var alertMessage: String {
        if LocaleHelper.isEnglish {
            switch self {
            case .allowed:
                return ""
            case .alreadySubscribedAnnual:
                return "You already have an active Annual Pro subscription."
            case .lifetimeAlreadyUnlocked:
                return "You already own Lifetime Pro. All Pro features are permanently unlocked."
            }
        }
        switch self {
        case .allowed:
            return ""
        case .alreadySubscribedAnnual:
            return String(localized: "paywall_already_subscribed_annual_msg", defaultValue: "您已擁有有效的年費 PRO 訂閱。")
        case .lifetimeAlreadyUnlocked:
            return String(localized: "paywall_lifetime_unlocked_msg", defaultValue: "所有 PRO 功能皆已永久解鎖。")
        }
    }
}

@MainActor
public final class StoreKitManager: ObservableObject {
    public static let shared = StoreKitManager()
    
    // MARK: - Product Identifiers
    public nonisolated static let lifetimeID = "com.chunchieh.fielddogwater.lifetime"
    public nonisolated static let annualID = "com.chunchieh.fielddogwater.annual"
    public nonisolated static let yearlyID = annualID
    
    public nonisolated static let allProductIDs: Set<String> = [
        lifetimeID,
        annualID
    ]
    
    public nonisolated static let legacyProductIDs: Set<String> = [
        "com.fielddogwater.premium.lifetime",
        "com.fielddogwater.premium.yearly",
        "com.chunchieh.fielddogwater.yearly"
    ]
    
    public nonisolated static var allRecognizedProductIDs: Set<String> {
        allProductIDs.union(legacyProductIDs)
    }
    
    // MARK: - Published State
    @Published public private(set) var products: [Product] = []
    @Published public private(set) var purchasedProductIDs: Set<String> = []
    @Published public private(set) var isPremiumUnlocked: Bool = false
    @Published public private(set) var activeSubscriptionID: String?
    @Published public var isLoading: Bool = false
    @Published public var errorMessage: String?
    
    public var hasPremiumAccess: Bool {
        isPremiumUnlocked
    }
    
    public var hasLifetimePro: Bool {
        purchasedProductIDs.contains(Self.lifetimeID) || purchasedProductIDs.contains("com.fielddogwater.premium.lifetime")
    }
    
    public var hasAnnualPro: Bool {
        purchasedProductIDs.contains(Self.annualID) || purchasedProductIDs.contains(Self.yearlyID) || purchasedProductIDs.contains("com.fielddogwater.premium.yearly")
    }
    
    #if DEBUG
    @Published public var debugCurrentEntitlementsCount: Int = 0
    @Published public var debugHasLifetimeInCurrentEntitlements: Bool = false
    @Published public var debugLastVerificationStatus: String = "None"
    public var instanceAddress: String {
        String(describing: Unmanaged.passUnretained(self).toOpaque())
    }
    #endif
    
    public func checkDuplicatePurchase(for productID: String) -> DuplicatePurchaseStatus {
        // 1. If user already owns Lifetime Pro, block all further purchases
        if hasLifetimePro {
            return .lifetimeAlreadyUnlocked
        }
        
        // 2. If user already has active Annual Pro and tries to buy Annual Pro again
        if productID == Self.annualID || productID == Self.yearlyID || productID == "com.fielddogwater.premium.yearly" {
            if activeSubscriptionID == Self.annualID || activeSubscriptionID == Self.yearlyID || activeSubscriptionID == "com.fielddogwater.premium.yearly" {
                return .alreadySubscribedAnnual
            }
            return .allowed
        }
        
        // 3. Lifetime Pro purchase (allowed unless Lifetime is already owned)
        if productID == Self.lifetimeID || productID == "com.fielddogwater.premium.lifetime" {
            if hasLifetimePro {
                return .lifetimeAlreadyUnlocked
            }
            return .allowed
        }
        
        return .allowed
    }
    
    // MARK: - Persistence Keys
    private enum StorageKey {
        static let purchasedProductIDs = "fielddogwater_storekit_purchased_product_ids"
        static let isPremiumUnlocked = "fielddogwater_storekit_is_premium_unlocked"
        static let hasLifetimePro = "fielddogwater_storekit_has_lifetime_pro"
        static let hasAnnualPro = "fielddogwater_storekit_has_annual_pro"
        static let annualExpirationDate = "fielddogwater_storekit_annual_expiration_date"
        static let activeSubscriptionID = "fielddogwater_storekit_active_subscription_id"
    }
    
    private func persistEntitlementState() {
        let idsArray = Array(purchasedProductIDs)
        UserDefaults.standard.set(idsArray, forKey: StorageKey.purchasedProductIDs)
        UserDefaults.standard.set(isPremiumUnlocked, forKey: StorageKey.isPremiumUnlocked)
        UserDefaults.standard.set(hasLifetimePro, forKey: StorageKey.hasLifetimePro)
        UserDefaults.standard.set(hasAnnualPro, forKey: StorageKey.hasAnnualPro)
        UserDefaults.standard.set(activeSubscriptionID, forKey: StorageKey.activeSubscriptionID)
        NotificationCenter.default.post(name: .premiumEntitlementDidChange, object: nil)
    }
    
    private var updateListenerTask: Task<Void, Error>?
    
    public init() {
        print("[StoreKit DEBUG] Initializing StoreKitManager singleton...")
        
        // Restore verified entitlement state from persistent cache
        let cachedIDs = UserDefaults.standard.stringArray(forKey: StorageKey.purchasedProductIDs) ?? []
        let cachedPremium = UserDefaults.standard.bool(forKey: StorageKey.isPremiumUnlocked)
        let cachedLifetime = UserDefaults.standard.bool(forKey: StorageKey.hasLifetimePro)
        let cachedAnnual = UserDefaults.standard.bool(forKey: StorageKey.hasAnnualPro)
        let cachedSubID = UserDefaults.standard.string(forKey: StorageKey.activeSubscriptionID)
        let cachedAnnualExp = UserDefaults.standard.object(forKey: StorageKey.annualExpirationDate) as? Date
        
        var restoredIDs = Set(cachedIDs)
        if cachedLifetime {
            restoredIDs.insert(Self.lifetimeID)
        }
        if cachedAnnual && (cachedAnnualExp == nil || cachedAnnualExp! > Date()) {
            restoredIDs.insert(Self.annualID)
        }
        
        self.purchasedProductIDs = restoredIDs
        self.isPremiumUnlocked = cachedPremium || cachedLifetime || cachedAnnual || !restoredIDs.isEmpty
        self.activeSubscriptionID = cachedSubID
        
        print("[StoreKit DEBUG] Restored initial entitlement state: purchasedProductIDs=\(self.purchasedProductIDs), isPremiumUnlocked=\(self.isPremiumUnlocked)")
        
        updateListenerTask = listenForTransactions()
        
        Task {
            await loadProducts()
            await updatePurchasedProducts()
        }
    }
    
    deinit {
        updateListenerTask?.cancel()
    }
    
    // MARK: - Background Transaction Listener
    private func listenForTransactions() -> Task<Void, Error> {
        return Task.detached { [weak self] in
            for await result in Transaction.updates {
                do {
                    guard let self = self else { return }
                    let transaction = try self.checkVerified(result)
                    print("[StoreKit DEBUG] Transaction.updates received: product ID: \(transaction.productID), transaction ID: \(transaction.id)")
                    print("[StoreKit DEBUG] transaction.originalID: \(transaction.originalID)")
                    print("[StoreKit DEBUG] revocationDate: \(String(describing: transaction.revocationDate))")
                    print("[StoreKit DEBUG] expirationDate: \(String(describing: transaction.expirationDate))")
                    
                    guard Self.allRecognizedProductIDs.contains(transaction.productID) else {
                        await transaction.finish()
                        continue
                    }
                    
                    if self.isTransactionActive(transaction) {
                        await self.deliverEntitlement(for: transaction)
                        await transaction.finish()
                        await self.updatePurchasedProducts()
                        print("[StoreKit DEBUG] Finished Transaction.updates transaction ID: \(transaction.id)")
                    } else if transaction.revocationDate != nil {
                        await self.handleRevocation(for: transaction.productID)
                        await transaction.finish()
                        await self.updatePurchasedProducts()
                    } else {
                        await transaction.finish()
                    }
                } catch {
                    print("[StoreKit DEBUG] Transaction.updates verification error: \(error)")
                }
            }
        }
    }
    
    @MainActor
    public func handleRevocation(for productID: String) {
        print("[StoreKit DEBUG] Handling revocation for product ID: \(productID)")
        self.purchasedProductIDs.remove(productID)
        if productID == Self.lifetimeID || productID == "com.fielddogwater.premium.lifetime" {
            self.purchasedProductIDs.remove(Self.lifetimeID)
            self.purchasedProductIDs.remove("com.fielddogwater.premium.lifetime")
        }
        if productID == self.activeSubscriptionID {
            self.activeSubscriptionID = nil
        }
        self.isPremiumUnlocked = !self.purchasedProductIDs.isEmpty
        persistEntitlementState()
        self.objectWillChange.send()
    }
    
    @MainActor
    public func deliverEntitlement(for transaction: StoreKit.Transaction) {
        guard Self.allRecognizedProductIDs.contains(transaction.productID) && isTransactionActive(transaction) else {
            return
        }
        self.purchasedProductIDs.insert(transaction.productID)
        self.isPremiumUnlocked = true
        if transaction.productID == Self.yearlyID || transaction.productID == Self.annualID || transaction.productID == "com.fielddogwater.premium.yearly" {
            self.activeSubscriptionID = Self.yearlyID
            if let exp = transaction.expirationDate {
                UserDefaults.standard.set(exp, forKey: StorageKey.annualExpirationDate)
            }
            print("[StoreKit DEBUG] Delivered Annual Pro entitlement: \(transaction.productID)")
        } else {
            self.purchasedProductIDs.insert(Self.lifetimeID)
            print("[StoreKit DEBUG] Delivered Lifetime Pro entitlement: \(transaction.productID)")
        }
        persistEntitlementState()
        self.objectWillChange.send()
        
        print("[StoreKit DEBUG] isPremiumUnlocked = \(self.isPremiumUnlocked)")
        print("[StoreKit DEBUG] hasLifetimePro = \(self.hasLifetimePro)")
        print("[StoreKit DEBUG] hasAnnualPro = \(self.hasAnnualPro)")
        print("[StoreKit DEBUG] purchasedProductIDs = \(self.purchasedProductIDs)")
    }
    
    @MainActor
    public func handleTransactionUpdate(_ transaction: StoreKit.Transaction) async {
        deliverEntitlement(for: transaction)
        await transaction.finish()
        await updatePurchasedProducts()
    }
    
    // MARK: - Load Products
    public func loadProducts() async {
        isLoading = true
        errorMessage = nil
        print("[StoreKit DEBUG] requested product IDs: \(Self.allProductIDs)")
        do {
            let loadedProducts = try await Product.products(for: Self.allProductIDs)
            print("[StoreKit DEBUG] Loaded \(loadedProducts.count) products from App Store:")
            for p in loadedProducts {
                print("[StoreKit DEBUG]   - \(p.id): \(p.displayName) (\(p.displayPrice)) [type: \(p.type)]")
            }
            
            #if DEBUG
            let currentStorefront = await Storefront.current
            let storefrontCountry = currentStorefront?.countryCode ?? "nil"
            let storefrontID = currentStorefront?.id ?? "nil"
            
            for p in loadedProducts {
                if p.id == Self.annualID || p.id == Self.yearlyID {
                    print("[ANNUAL LOCALIZATION DEBUG]")
                    print("1. product.id = \(p.id)")
                    print("2. product.displayName = \(p.displayName)")
                    print("3. product.description = \(p.description)")
                    print("4. product.displayPrice = \(p.displayPrice)")
                    print("5. Storefront.current?.countryCode = \(storefrontCountry)")
                    print("6. Storefront.current?.id = \(storefrontID)")
                    print("7. Locale.current.identifier = \(Locale.current.identifier)")
                    print("Locale.preferredLanguages = \(Locale.preferredLanguages.first ?? "nil")")
                    print("Bundle.main.preferredLocalizations = \(Bundle.main.preferredLocalizations.first ?? "nil")")
                } else if p.id == Self.lifetimeID {
                    print("[LIFETIME LOCALIZATION DEBUG]")
                    print("1. product.id = \(p.id)")
                    print("2. product.displayName = \(p.displayName)")
                    print("3. product.description = \(p.description)")
                    print("4. product.displayPrice = \(p.displayPrice)")
                    print("5. Storefront.current?.countryCode = \(storefrontCountry)")
                    print("6. Storefront.current?.id = \(storefrontID)")
                    print("7. Locale.current.identifier = \(Locale.current.identifier)")
                    print("Locale.preferredLanguages = \(Locale.preferredLanguages.first ?? "nil")")
                    print("Bundle.main.preferredLocalizations = \(Bundle.main.preferredLocalizations.first ?? "nil")")
                }
            }
            #endif
            
            // Sort products by Lifetime first (default selected plan), then Annual
            self.products = loadedProducts.sorted { p1, p2 in
                if p1.id == Self.lifetimeID || p1.id == "com.fielddogwater.premium.lifetime" { return true }
                if p2.id == Self.lifetimeID || p2.id == "com.fielddogwater.premium.lifetime" { return false }
                if p1.id == Self.yearlyID || p1.id == Self.annualID { return true }
                return false
            }
            isLoading = false
        } catch {
            print("[StoreKit DEBUG] Failed to load products: \(error)")
            self.errorMessage = "\(String(localized: "store_err_product_not_found", defaultValue: "Failed to load products")): \(error.localizedDescription)"
            self.isLoading = false
        }
    }
    
    // MARK: - Purchase Flow
    public func purchase(_ product: Product) async throws -> Bool {
        let duplicateStatus = checkDuplicatePurchase(for: product.id)
        if duplicateStatus.isBlocked {
            print("[StoreKit DEBUG] purchase blocked: duplicate purchase status = \(duplicateStatus)")
            return false
        }
        
        isLoading = true
        errorMessage = nil
        
        let beforeState = self.isPremiumUnlocked
        print("[ANNUAL DEBUG] purchase started")
        print("[ANNUAL DEBUG] selected product.id = \(product.id)")
        print("[ANNUAL DEBUG] isPremiumUnlocked BEFORE = \(beforeState)")
        print("[StoreKit DEBUG] purchase started")
        print("[StoreKit DEBUG] requested productID: \(product.id)")
        print("[StoreKit DEBUG] isPremiumUnlocked BEFORE: \(beforeState)")
        print("[REAL PURCHASE] selected product.id = \(product.id)")
        print("[REAL PURCHASE] selected product.displayName = \(product.displayName)")
        print("[REAL PURCHASE] selected product.displayPrice = \(product.displayPrice)")
        
        #if DEBUG
        let purchaseStorefront = await Storefront.current
        let purchaseCountry = purchaseStorefront?.countryCode ?? "nil"
        let purchaseStoreID = purchaseStorefront?.id ?? "nil"
        if product.id == Self.annualID || product.id == Self.yearlyID {
            print("[ANNUAL LOCALIZATION DEBUG]")
            print("1. product.id = \(product.id)")
            print("2. product.displayName = \(product.displayName)")
            print("3. product.description = \(product.description)")
            print("4. product.displayPrice = \(product.displayPrice)")
            print("5. Storefront.current?.countryCode = \(purchaseCountry)")
            print("6. Storefront.current?.id = \(purchaseStoreID)")
            print("7. Locale.current.identifier = \(Locale.current.identifier)")
            print("Locale.preferredLanguages = \(Locale.preferredLanguages.first ?? "nil")")
            print("Bundle.main.preferredLocalizations = \(Bundle.main.preferredLocalizations.first ?? "nil")")
        } else if product.id == Self.lifetimeID {
            print("[LIFETIME LOCALIZATION DEBUG]")
            print("1. product.id = \(product.id)")
            print("2. product.displayName = \(product.displayName)")
            print("3. product.description = \(product.description)")
            print("4. product.displayPrice = \(product.displayPrice)")
            print("5. Storefront.current?.countryCode = \(purchaseCountry)")
            print("6. Storefront.current?.id = \(purchaseStoreID)")
            print("7. Locale.current.identifier = \(Locale.current.identifier)")
            print("Locale.preferredLanguages = \(Locale.preferredLanguages.first ?? "nil")")
            print("Bundle.main.preferredLocalizations = \(Bundle.main.preferredLocalizations.first ?? "nil")")
        }
        #endif
        
        do {
            let result = try await product.purchase()
            
            switch result {
            case .success(let verification):
                print("[ANNUAL DEBUG] purchase result = SUCCESS")
                print("[StoreKit DEBUG] purchase result: .success")
                print("[REAL PURCHASE] purchase result = .success")
                
                // 1. Verify transaction cryptographically
                let transaction: StoreKit.Transaction
                do {
                    transaction = try checkVerified(verification)
                    print("[ANNUAL DEBUG] verification = VERIFIED")
                } catch {
                    print("[ANNUAL DEBUG] verification = UNVERIFIED")
                    throw error
                }
                
                print("[ANNUAL DEBUG] transaction.productID = \(transaction.productID)")
                print("[ANNUAL DEBUG] transaction.id = \(transaction.id)")
                print("[ANNUAL DEBUG] expirationDate = \(String(describing: transaction.expirationDate))")
                print("[ANNUAL DEBUG] revocationDate = \(String(describing: transaction.revocationDate))")
                print("[StoreKit DEBUG] transaction.productID: \(transaction.productID)")
                print("[StoreKit DEBUG] transaction.id: \(transaction.id)")
                print("[StoreKit DEBUG] transaction.originalID: \(transaction.originalID)")
                print("[StoreKit DEBUG] verification result: VERIFIED")
                print("[REAL PURCHASE] transaction.productID = \(transaction.productID)")
                print("[REAL PURCHASE] transaction.id = \(transaction.id)")
                print("[REAL PURCHASE] verified = true")
                print("[StoreKit DEBUG] revocationDate: \(String(describing: transaction.revocationDate))")
                print("[StoreKit DEBUG] expirationDate: \(String(describing: transaction.expirationDate))")
                
                // 2. Validate product ID & active status
                guard Self.allRecognizedProductIDs.contains(transaction.productID), isTransactionActive(transaction) else {
                    print("[StoreKit DEBUG] Transaction not active or unrecognized: \(transaction.productID)")
                    isLoading = false
                    return false
                }
                
                // 3. Immediately deliver PRO entitlement to local state, persist, and notify SwiftUI
                print("[StoreKit DEBUG] deliverEntitlement called")
                deliverEntitlement(for: transaction)
                print("[StoreKit DEBUG] purchasedProductIDs after delivery: \(self.purchasedProductIDs)")
                print("[StoreKit DEBUG] hasLifetimePro after delivery: \(self.hasLifetimePro)")
                print("[StoreKit DEBUG] isPremiumUnlocked after delivery: \(self.isPremiumUnlocked)")
                
                #if DEBUG
                self.isEntitlementDeliveredBeforeFinish = true
                #endif
                
                // 4. Finish transaction ONLY AFTER PRO entitlement is successfully unlocked, persisted, and delivered to UI
                await transaction.finish()
                print("[StoreKit DEBUG] transaction.finish called (transaction.id: \(transaction.id))")
                
                #if DEBUG
                self.lastFinishedTransactionID = transaction.id
                #endif
                
                // 5. Synchronize full entitlements state (StoreKit Transaction.currentEntitlements now reflects finished transaction)
                await updatePurchasedProducts()
                
                print("[ANNUAL DEBUG] isPremiumUnlocked AFTER = \(self.isPremiumUnlocked)")
                print("[ANNUAL DEBUG] hasPremiumAccess = \(self.hasPremiumAccess)")
                print("[StoreKit DEBUG] purchasedProductIDs: \(self.purchasedProductIDs)")
                print("[StoreKit DEBUG] isPremiumUnlocked AFTER: \(self.isPremiumUnlocked)")
                
                isLoading = false
                return true
                
            case .userCancelled:
                print("[StoreKit DEBUG] purchase result: .userCancelled")
                isLoading = false
                throw StoreError.userCancelled
                
            case .pending:
                print("[StoreKit DEBUG] purchase result: .pending")
                isLoading = false
                throw StoreError.pending
                
            @unknown default:
                print("[StoreKit DEBUG] purchase result: unknown default")
                isLoading = false
                throw StoreError.unknown
            }
        } catch {
            let nsError = error as NSError
            print("[StoreKit ERROR] purchase failed:")
            print("[StoreKit ERROR]   product.id: \(product.id)")
            print("[StoreKit ERROR]   product.displayName: \(product.displayName)")
            print("[StoreKit ERROR]   error domain: \(nsError.domain)")
            print("[StoreKit ERROR]   error code: \(nsError.code)")
            print("[StoreKit ERROR]   localizedDescription: \(error.localizedDescription)")
            print("[StoreKit ERROR]   canMakePayments: \(AppStore.canMakePayments)")
            #if DEBUG
            print("[StoreKit ERROR]   environment: Sandbox / Development")
            #else
            print("[StoreKit ERROR]   environment: Production")
            #endif
            print("[StoreKit DEBUG] purchase failed with error: \(error)")
            isLoading = false
            throw error
        }
    }
    
    // MARK: - Restore Purchases
    public func restorePurchases() async {
        isLoading = true
        errorMessage = nil
        let beforeState = self.isPremiumUnlocked
        print("[StoreKit DEBUG] restorePurchases requested")
        print("[StoreKit DEBUG] isPremiumUnlocked BEFORE: \(beforeState)")
        
        do {
            #if DEBUG
            if let customSync = syncAppStoreHandler {
                try await customSync()
            } else {
                try await AppStore.sync()
            }
            #else
            try await AppStore.sync()
            #endif
            
            await updatePurchasedProducts()
            print("[StoreKit DEBUG] restorePurchases completed: purchasedProductIDs=\(purchasedProductIDs), isPremiumUnlocked=\(isPremiumUnlocked)")
            print("[StoreKit DEBUG] isPremiumUnlocked AFTER: \(self.isPremiumUnlocked)")
            isLoading = false
        } catch {
            print("[StoreKit DEBUG] restorePurchases failed: \(error)")
            self.errorMessage = "\(String(localized: "store_err_failed_verification", defaultValue: "Failed to restore purchases")): \(error.localizedDescription)"
            isLoading = false
        }
    }
    
    // MARK: - Cryptographic Verification
    public nonisolated func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified(_, let error):
            print("[StoreKit DEBUG] verification result: UNVERIFIED (\(error))")
            #if DEBUG
            Task { @MainActor in
                StoreKitManager.shared.debugLastVerificationStatus = "UNVERIFIED: \(error.localizedDescription)"
            }
            #endif
            throw StoreError.failedVerification
        case .verified(let safe):
            print("[StoreKit DEBUG] verification result: VERIFIED")
            #if DEBUG
            Task { @MainActor in
                StoreKitManager.shared.debugLastVerificationStatus = "VERIFIED"
            }
            #endif
            return safe
        }
    }
    
    // MARK: - Entitlement Validity Evaluation
    public nonisolated func isTransactionActive(_ transaction: StoreKit.Transaction) -> Bool {
        // 1. If revoked or refunded by Apple, not active
        if let revocationDate = transaction.revocationDate {
            print("[StoreKit DEBUG] revocation date: \(revocationDate) - Transaction revoked")
            return false
        }
        
        // 2. If upgraded within subscription group, this older subscription is superseded
        if transaction.isUpgraded {
            print("[StoreKit DEBUG] transaction \(transaction.id) isUpgraded=true - Skipping superseded tier")
            return false
        }
        
        // 3. For subscriptions (Annual): check expirationDate
        if let expirationDate = transaction.expirationDate {
            let now = Date()
            let isActive = expirationDate > now
            print("[StoreKit DEBUG] expiration date: \(expirationDate) (now: \(now), active: \(isActive))")
            return isActive
        }
        
        // 4. Non-consumable (Lifetime) or non-expiring product: valid if not revoked
        print("[StoreKit DEBUG] non-consumable (Lifetime) transaction \(transaction.id) is active")
        return true
    }
    
    // MARK: - Refresh Entitlements
    public func updatePurchasedProducts() async {
        var activeProductIDs: Set<String> = []
        var activeID: String? = nil
        var currentEntitlementIDs: [String] = []
        var lifetimeRevoked = false
        var hasLifetimeInEntitlements = false
        var annualRevoked = false
        var hasAnnualInEntitlements = false
        var annualExpirationFromEntitlements: Date? = nil
        var entitlementsCount = 0
        
        print("[StoreKit DEBUG] Reading Transaction.currentEntitlements...")
        
        for await result in Transaction.currentEntitlements {
            entitlementsCount += 1
            let rawTransaction: StoreKit.Transaction
            let isVerified: Bool
            switch result {
            case .verified(let safe):
                rawTransaction = safe
                isVerified = true
            case .unverified(let unverifiedTx, _):
                rawTransaction = unverifiedTx
                isVerified = false
            }
            
            let isAnnualProduct = (rawTransaction.productID == Self.annualID || rawTransaction.productID == Self.yearlyID || rawTransaction.productID == "com.fielddogwater.premium.yearly")
            
            if isAnnualProduct {
                print("[ANNUAL DEBUG] entitlement productID = \(rawTransaction.productID)")
                print("[ANNUAL DEBUG] verified = \(isVerified ? "VERIFIED" : "UNVERIFIED")")
                print("[ANNUAL DEBUG] expirationDate = \(String(describing: rawTransaction.expirationDate))")
                print("[ANNUAL DEBUG] now = \(Date())")
                let active = isTransactionActive(rawTransaction)
                print("[ANNUAL DEBUG] isActive = \(active)")
            }
            
            do {
                let transaction = try checkVerified(result)
                currentEntitlementIDs.append(transaction.productID)
                print("[StoreKit DEBUG] currentEntitlement transaction ID: \(transaction.id), product ID: \(transaction.productID), exp: \(String(describing: transaction.expirationDate)), rev: \(String(describing: transaction.revocationDate))")
                
                if Self.allRecognizedProductIDs.contains(transaction.productID) {
                    if isTransactionActive(transaction) {
                        activeProductIDs.insert(transaction.productID)
                        if transaction.productID == Self.lifetimeID || transaction.productID == "com.fielddogwater.premium.lifetime" {
                            hasLifetimeInEntitlements = true
                        }
                        if isAnnualProduct {
                            hasAnnualInEntitlements = true
                            annualExpirationFromEntitlements = transaction.expirationDate
                        }
                    } else if transaction.revocationDate != nil {
                        if transaction.productID == Self.lifetimeID || transaction.productID == "com.fielddogwater.premium.lifetime" {
                            lifetimeRevoked = true
                        }
                        if isAnnualProduct {
                            annualRevoked = true
                        }
                    }
                }
            } catch {
                print("[StoreKit DEBUG] currentEntitlement verification result: UNVERIFIED / error: \(error)")
            }
        }
        
        print("[ANNUAL DEBUG] currentEntitlements contains annual = \(hasAnnualInEntitlements ? "true" : "false")")
        
        #if DEBUG
        self.debugCurrentEntitlementsCount = entitlementsCount
        self.debugHasLifetimeInCurrentEntitlements = hasLifetimeInEntitlements
        #endif
        
        print("[StoreKit DEBUG] currentEntitlement product IDs: \(currentEntitlementIDs)")
        print("[StoreKit DEBUG] currentEntitlements count: \(entitlementsCount), hasLifetimeInEntitlements: \(hasLifetimeInEntitlements)")
        
        // 1. Lifetime Pro Non-Consumable Permanence & Revocation Rule:
        let wasLifetimeDelivered = self.hasLifetimePro || UserDefaults.standard.bool(forKey: StorageKey.hasLifetimePro)
        if hasLifetimeInEntitlements {
            activeProductIDs.insert(Self.lifetimeID)
        } else if lifetimeRevoked {
            activeProductIDs.remove(Self.lifetimeID)
            activeProductIDs.remove("com.fielddogwater.premium.lifetime")
            UserDefaults.standard.removeObject(forKey: StorageKey.hasLifetimePro)
        } else if wasLifetimeDelivered {
            print("[StoreKit DEBUG] Retaining previously verified Lifetime Pro (not revoked by Apple)")
            activeProductIDs.insert(Self.lifetimeID)
        }
        
        // 2. Annual Pro Subscription Symmetric Protection & Revocation Rule:
        let cachedSubID = UserDefaults.standard.string(forKey: StorageKey.activeSubscriptionID)
        let cachedAnnualExp = UserDefaults.standard.object(forKey: StorageKey.annualExpirationDate) as? Date
        let wasAnnualDelivered = self.hasAnnualPro || UserDefaults.standard.bool(forKey: StorageKey.hasAnnualPro) || (cachedSubID == Self.annualID || cachedSubID == Self.yearlyID) || self.purchasedProductIDs.contains(Self.annualID) || self.purchasedProductIDs.contains(Self.yearlyID)
        
        if hasAnnualInEntitlements {
            activeProductIDs.insert(Self.annualID)
            if let exp = annualExpirationFromEntitlements {
                UserDefaults.standard.set(exp, forKey: StorageKey.annualExpirationDate)
            }
        } else if annualRevoked {
            activeProductIDs.remove(Self.annualID)
            activeProductIDs.remove(Self.yearlyID)
            activeProductIDs.remove("com.fielddogwater.premium.yearly")
            UserDefaults.standard.removeObject(forKey: StorageKey.hasAnnualPro)
            UserDefaults.standard.removeObject(forKey: StorageKey.activeSubscriptionID)
            UserDefaults.standard.removeObject(forKey: StorageKey.annualExpirationDate)
        } else if wasAnnualDelivered {
            let isExpValid = (cachedAnnualExp == nil || cachedAnnualExp! > Date())
            if isExpValid {
                print("[StoreKit DEBUG] Retaining previously verified Annual Pro (not revoked by Apple, exp: \(String(describing: cachedAnnualExp)))")
                print("[ANNUAL DEBUG] Retaining previously verified Annual Pro")
                activeProductIDs.insert(Self.annualID)
            } else {
                print("[StoreKit DEBUG] Annual Pro expired at \(String(describing: cachedAnnualExp))")
                UserDefaults.standard.removeObject(forKey: StorageKey.hasAnnualPro)
                UserDefaults.standard.removeObject(forKey: StorageKey.activeSubscriptionID)
                UserDefaults.standard.removeObject(forKey: StorageKey.annualExpirationDate)
            }
        }
        
        // Priority for activeSubscriptionID: Annual (excluding lifetime non-consumable)
        if activeProductIDs.contains(Self.annualID) || activeProductIDs.contains(Self.yearlyID) || activeProductIDs.contains("com.fielddogwater.premium.yearly") {
            activeID = Self.yearlyID
        } else {
            activeID = nil
        }
        
        let beforeState = self.isPremiumUnlocked
        self.purchasedProductIDs = activeProductIDs
        self.isPremiumUnlocked = !activeProductIDs.isEmpty
        self.activeSubscriptionID = activeID
        
        persistEntitlementState()
        self.objectWillChange.send()
        
        print("[StoreKit DEBUG] purchasedProductIDs: \(self.purchasedProductIDs)")
        print("[StoreKit DEBUG] activeSubscriptionID: \(String(describing: self.activeSubscriptionID))")
        print("[StoreKit DEBUG] isPremiumUnlocked BEFORE: \(beforeState)")
        print("[StoreKit DEBUG] isPremiumUnlocked AFTER: \(self.isPremiumUnlocked)")
        print("[ANNUAL DEBUG] isPremiumUnlocked AFTER = \(self.isPremiumUnlocked)")
        print("[ANNUAL DEBUG] hasPremiumAccess = \(self.hasPremiumAccess)")
    }
    
    #if DEBUG
    public var lastFinishedTransactionID: UInt64? = nil
    public var isEntitlementDeliveredBeforeFinish: Bool = false
    public var syncAppStoreHandler: (() async throws -> Void)?
    
    /// For Unit Testing / Debug Simulator preview
    public func setDebugPremiumState(unlocked: Bool, activeSubscriptionID: String? = nil, isLifetime: Bool = false) {
        self.isPremiumUnlocked = unlocked
        if unlocked {
            if isLifetime {
                self.purchasedProductIDs = [Self.lifetimeID]
                self.activeSubscriptionID = nil
            } else {
                let subID = activeSubscriptionID ?? Self.yearlyID
                self.purchasedProductIDs = [subID]
                self.activeSubscriptionID = subID
            }
        } else {
            self.purchasedProductIDs.removeAll()
            self.activeSubscriptionID = nil
        }
        persistEntitlementState()
        self.objectWillChange.send()
    }
    
    /// Test helper to simulate transaction delivery
    public func simulateTransactionDelivery(productID: String, isVerified: Bool, isRevoked: Bool = false, expirationDate: Date? = nil) throws -> Bool {
        guard isVerified else {
            throw StoreError.failedVerification
        }
        guard Self.allRecognizedProductIDs.contains(productID) else {
            return false
        }
        if isRevoked {
            handleRevocation(for: productID)
            return false
        }
        if let exp = expirationDate, exp <= Date() {
            return false
        }
        
        self.purchasedProductIDs.insert(productID)
        self.isPremiumUnlocked = true
        if productID == Self.annualID || productID == Self.yearlyID || productID == "com.fielddogwater.premium.yearly" {
            self.activeSubscriptionID = Self.yearlyID
        } else {
            self.purchasedProductIDs.insert(Self.lifetimeID)
        }
        self.isEntitlementDeliveredBeforeFinish = true
        persistEntitlementState()
        self.objectWillChange.send()
        return true
    }
    #endif
}

