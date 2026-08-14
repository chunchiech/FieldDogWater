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

public enum StoreError: LocalizedError {
    case failedVerification
    case productNotFound
    case userCancelled
    case pending
    case unknown
    
    public var errorDescription: String? {
        switch self {
        case .failedVerification:
            return String(localized: "store_err_failed_verification", defaultValue: "無法驗證交易憑證，請稍後重試。")
        case .productNotFound:
            return String(localized: "store_err_product_not_found", defaultValue: "找不到對應的訂閱商品。")
        case .userCancelled:
            return String(localized: "store_err_user_cancelled", defaultValue: "購買已取消。")
        case .pending:
            return String(localized: "store_err_pending", defaultValue: "購買正在等待授權處理中。")
        case .unknown:
            return String(localized: "store_err_unknown", defaultValue: "發生未知錯誤，請重試。")
        }
    }
}

@MainActor
public final class StoreKitManager: ObservableObject {
    public static let shared = StoreKitManager()
    
    // Product Identifiers
    public static let monthlyID = "com.fielddogwater.premium.monthly"
    public static let yearlyID = "com.fielddogwater.premium.yearly"
    public static let lifetimeID = "com.fielddogwater.premium.lifetime"
    
    public static let allProductIDs: Set<String> = [
        monthlyID,
        yearlyID,
        lifetimeID
    ]
    
    @Published public private(set) var products: [Product] = []
    @Published public private(set) var isPremiumUnlocked: Bool = false
    @Published public private(set) var activeSubscriptionID: String?
    @Published public var isLoading: Bool = false
    @Published public var errorMessage: String?
    
    private var updateListenerTask: Task<Void, Error>?
    
    public init() {
        // Start listening for transaction updates
        updateListenerTask = listenForTransactions()
        
        Task {
            await loadProducts()
            await updatePurchasedProducts()
        }
    }
    
    deinit {
        updateListenerTask?.cancel()
    }
    
    /// Listen for transactions that occur outside of the app (e.g. renewals, family sharing)
    private func listenForTransactions() -> Task<Void, Error> {
        return Task.detached {
            for await result in Transaction.updates {
                do {
                    let transaction = try self.checkVerified(result)
                    await self.updatePurchasedProducts()
                    await transaction.finish()
                } catch {
                    print("Transaction verification failed: \(error)")
                }
            }
        }
    }
    
    /// Request products from App Store
    public func loadProducts() async {
        isLoading = true
        errorMessage = nil
        do {
            let loadedProducts = try await Product.products(for: Self.allProductIDs)
            // Sort by yearly, monthly, lifetime
            self.products = loadedProducts.sorted { p1, p2 in
                if p1.id == Self.yearlyID { return true }
                if p2.id == Self.yearlyID { return false }
                if p1.id == Self.monthlyID { return true }
                return false
            }
            isLoading = false
        } catch {
            self.errorMessage = "\(String(localized: "store_err_product_not_found", defaultValue: "載入商品失敗"))：\(error.localizedDescription)"
            self.isLoading = false
        }
    }
    
    /// Purchase a StoreKit product
    public func purchase(_ product: Product) async throws -> Bool {
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await product.purchase()
            
            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                await updatePurchasedProducts()
                await transaction.finish()
                isLoading = false
                return true
                
            case .userCancelled:
                isLoading = false
                throw StoreError.userCancelled
                
            case .pending:
                isLoading = false
                throw StoreError.pending
                
            @unknown default:
                isLoading = false
                throw StoreError.unknown
            }
        } catch {
            isLoading = false
            throw error
        }
    }
    
    /// Restore user purchases
    public func restorePurchases() async {
        isLoading = true
        errorMessage = nil
        
        do {
            try await AppStore.sync()
            await updatePurchasedProducts()
            isLoading = false
        } catch {
            self.errorMessage = "\(String(localized: "store_err_failed_verification", defaultValue: "恢復購買失敗"))：\(error.localizedDescription)"
            self.isLoading = false
        }
    }
    
    /// Check verified transaction
    public nonisolated func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified(_, let error):
            throw error
        case .verified(let safe):
            return safe
        }
    }
    
    /// Refresh current entitlements directly from StoreKit 2 Transaction.currentEntitlements
    public func updatePurchasedProducts() async {
        var premiumActive = false
        var activeID: String? = nil
        
        for await result in Transaction.currentEntitlements {
            do {
                let transaction = try checkVerified(result)
                
                // If the transaction has been revoked or refunded, skip it
                if transaction.revocationDate != nil {
                    continue
                }
                
                if Self.allProductIDs.contains(transaction.productID) {
                    if let expirationDate = transaction.expirationDate {
                        if expirationDate > Date() {
                            premiumActive = true
                            activeID = transaction.productID
                        }
                    } else {
                        // Non-consumable Lifetime or active non-expiring product
                        premiumActive = true
                        activeID = transaction.productID
                    }
                }
            } catch {
                print("Failed to verify entitlement: \(error)")
            }
        }
        
        self.isPremiumUnlocked = premiumActive
        self.activeSubscriptionID = activeID
    }
    
    #if DEBUG
    /// For Unit Testing / Debug Simulator preview
    public func setDebugPremiumState(unlocked: Bool) {
        self.isPremiumUnlocked = unlocked
    }
    #endif
}
