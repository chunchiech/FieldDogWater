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
    case alreadySubscribedMonthly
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
            case .alreadySubscribedMonthly, .alreadySubscribedAnnual:
                return "Already Subscribed"
            case .lifetimeAlreadyUnlocked:
                return "Lifetime Pro Already Unlocked"
            }
        }
        switch self {
        case .allowed:
            return ""
        case .alreadySubscribedMonthly, .alreadySubscribedAnnual:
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
            case .alreadySubscribedMonthly:
                return "You already have an active Monthly Pro subscription."
            case .alreadySubscribedAnnual:
                return "You already have an active Annual Pro subscription."
            case .lifetimeAlreadyUnlocked:
                return "You already own Lifetime Pro. All Pro features are permanently unlocked."
            }
        }
        switch self {
        case .allowed:
            return ""
        case .alreadySubscribedMonthly:
            return String(localized: "paywall_already_subscribed_monthly_msg", defaultValue: "您已擁有有效的月費 PRO 訂閱。")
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
    public static let monthlyID = "com.chunchieh.fielddogwater.monthly"
    public static let annualID = "com.chunchieh.fielddogwater.annual"
    public static let yearlyID = annualID
    public static let lifetimeID = "com.chunchieh.fielddogwater.lifetime"
    
    public static let allProductIDs: Set<String> = [
        monthlyID,
        annualID,
        lifetimeID
    ]
    
    public static let legacyProductIDs: Set<String> = [
        "com.fielddogwater.premium.monthly",
        "com.fielddogwater.premium.yearly",
        "com.fielddogwater.premium.lifetime",
        "com.chunchieh.fielddogwater.yearly"
    ]
    
    public static var allRecognizedProductIDs: Set<String> {
        allProductIDs.union(legacyProductIDs)
    }
    
    // MARK: - Published State
    @Published public private(set) var products: [Product] = []
    @Published public private(set) var purchasedProductIDs: Set<String> = []
    @Published public private(set) var isPremiumUnlocked: Bool = false
    @Published public private(set) var activeSubscriptionID: String?
    @Published public var isLoading: Bool = false
    @Published public var errorMessage: String?
    
    public var hasLifetimePro: Bool {
        purchasedProductIDs.contains(Self.lifetimeID)
    }
    
    public func checkDuplicatePurchase(for productID: String) -> DuplicatePurchaseStatus {
        // 1. If user already owns Lifetime Pro, block all further purchases
        if hasLifetimePro {
            return .lifetimeAlreadyUnlocked
        }
        
        // 2. If user already has active Monthly Pro and tries to buy Monthly Pro again
        if productID == Self.monthlyID {
            if activeSubscriptionID == Self.monthlyID {
                return .alreadySubscribedMonthly
            }
            return .allowed
        }
        
        // 3. If user already has active Annual Pro and tries to buy Annual Pro again
        if productID == Self.annualID || productID == Self.yearlyID {
            if activeSubscriptionID == Self.annualID || activeSubscriptionID == Self.yearlyID {
                return .alreadySubscribedAnnual
            }
            return .allowed
        }
        
        // 4. Lifetime Pro purchase (allowed unless Lifetime is already owned)
        if productID == Self.lifetimeID {
            if hasLifetimePro {
                return .lifetimeAlreadyUnlocked
            }
            return .allowed
        }
        
        return .allowed
    }
    
    private var updateListenerTask: Task<Void, Error>?
    
    public init() {
        print("[StoreKit DEBUG] Initializing StoreKitManager singleton...")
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
                    await self.handleTransactionUpdate(transaction)
                    await transaction.finish()
                    print("[StoreKit DEBUG] Finished Transaction.updates transaction ID: \(transaction.id)")
                } catch {
                    print("[StoreKit DEBUG] Transaction.updates verification error: \(error)")
                }
            }
        }
    }
    
    @MainActor
    private func handleTransactionUpdate(_ transaction: StoreKit.Transaction) async {
        if Self.allRecognizedProductIDs.contains(transaction.productID) && isTransactionActive(transaction) {
            self.purchasedProductIDs.insert(transaction.productID)
            self.isPremiumUnlocked = true
            self.activeSubscriptionID = transaction.productID
            print("[StoreKit DEBUG] Transaction.updates directly unlocked: \(transaction.productID)")
        }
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
            
            // Sort products by Annual, Monthly, Lifetime
            self.products = loadedProducts.sorted { p1, p2 in
                if p1.id == Self.annualID || p1.id == Self.yearlyID { return true }
                if p2.id == Self.annualID || p2.id == Self.yearlyID { return false }
                if p1.id == Self.monthlyID { return true }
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
        print("[StoreKit DEBUG] requested product ID: \(product.id)")
        print("[StoreKit DEBUG] isPremiumUnlocked BEFORE: \(beforeState)")
        
        do {
            let result = try await product.purchase()
            
            switch result {
            case .success(let verification):
                print("[StoreKit DEBUG] purchase result: .success")
                
                let transaction = try checkVerified(verification)
                print("[StoreKit DEBUG] transaction product ID: \(transaction.productID)")
                print("[StoreKit DEBUG] transaction ID: \(transaction.id)")
                print("[StoreKit DEBUG] expiration date: \(String(describing: transaction.expirationDate))")
                print("[StoreKit DEBUG] revocation date: \(String(describing: transaction.revocationDate))")
                
                // Immediately grant entitlement if transaction is valid
                if Self.allRecognizedProductIDs.contains(transaction.productID) && isTransactionActive(transaction) {
                    self.purchasedProductIDs.insert(transaction.productID)
                    self.isPremiumUnlocked = true
                    self.activeSubscriptionID = transaction.productID
                    print("[StoreKit DEBUG] Directly unlocked from verified transaction: \(transaction.productID)")
                }
                
                // Finish transaction with Apple App Store
                await transaction.finish()
                print("[StoreKit DEBUG] Finished transaction with StoreKit")
                
                // Synchronize full entitlements state
                await updatePurchasedProducts()
                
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
            try await AppStore.sync()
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
            throw StoreError.failedVerification
        case .verified(let safe):
            print("[StoreKit DEBUG] verification result: VERIFIED")
            return safe
        }
    }
    
    // MARK: - Entitlement Validity Evaluation
    public func isTransactionActive(_ transaction: StoreKit.Transaction) -> Bool {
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
        
        // 3. For subscriptions (monthly / annual): check expirationDate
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
        
        print("[StoreKit DEBUG] Reading Transaction.currentEntitlements...")
        
        for await result in Transaction.currentEntitlements {
            do {
                let transaction = try checkVerified(result)
                currentEntitlementIDs.append(transaction.productID)
                print("[StoreKit DEBUG] currentEntitlement transaction ID: \(transaction.id), product ID: \(transaction.productID), exp: \(String(describing: transaction.expirationDate)), rev: \(String(describing: transaction.revocationDate))")
                
                if Self.allRecognizedProductIDs.contains(transaction.productID) && isTransactionActive(transaction) {
                    activeProductIDs.insert(transaction.productID)
                }
            } catch {
                print("[StoreKit DEBUG] currentEntitlement verification result: UNVERIFIED / error: \(error)")
            }
        }
        
        print("[StoreKit DEBUG] currentEntitlement product IDs: \(currentEntitlementIDs)")
        
        // Safeguard: If currentEntitlements is still catching up (StoreKit 2 indexing delay on device),
        // preserve the verified unlocked state from the current session purchase.
        if activeProductIDs.isEmpty, let sessionID = self.activeSubscriptionID, self.isPremiumUnlocked, Self.allRecognizedProductIDs.contains(sessionID) {
            print("[StoreKit DEBUG] Preserving active session entitlement: \(sessionID)")
            activeProductIDs.insert(sessionID)
        }
        
        // Priority for activeSubscriptionID: Annual > Monthly (excluding lifetime non-consumable)
        if activeProductIDs.contains(Self.annualID) || activeProductIDs.contains(Self.yearlyID) {
            activeID = Self.annualID
        } else if activeProductIDs.contains(Self.monthlyID) {
            activeID = Self.monthlyID
        } else {
            activeID = nil
        }
        
        let beforeState = self.isPremiumUnlocked
        self.purchasedProductIDs = activeProductIDs
        self.isPremiumUnlocked = !activeProductIDs.isEmpty
        self.activeSubscriptionID = activeID
        
        print("[StoreKit DEBUG] purchasedProductIDs: \(self.purchasedProductIDs)")
        print("[StoreKit DEBUG] activeSubscriptionID: \(String(describing: self.activeSubscriptionID))")
        print("[StoreKit DEBUG] isPremiumUnlocked BEFORE: \(beforeState)")
        print("[StoreKit DEBUG] isPremiumUnlocked AFTER: \(self.isPremiumUnlocked)")
    }
    
    #if DEBUG
    /// For Unit Testing / Debug Simulator preview
    public func setDebugPremiumState(unlocked: Bool, activeSubscriptionID: String? = nil, isLifetime: Bool = false) {
        self.isPremiumUnlocked = unlocked
        if unlocked {
            if isLifetime {
                self.purchasedProductIDs = [Self.lifetimeID]
                self.activeSubscriptionID = nil
            } else {
                let subID = activeSubscriptionID ?? Self.monthlyID
                self.purchasedProductIDs = [subID]
                self.activeSubscriptionID = subID
            }
        } else {
            self.purchasedProductIDs.removeAll()
            self.activeSubscriptionID = nil
        }
    }
    #endif
}

