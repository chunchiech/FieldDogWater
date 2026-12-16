//
//  PremiumPaywallView.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI
import StoreKit

public struct PremiumPaywallView: View {
    @ObservedObject var storeManager = StoreKitManager.shared
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedProductID: String = StoreKitManager.lifetimeID
    @State private var showingAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var showPrivacyPolicy = false
    @State private var showDogUnlockRules = false
    
    public var body: some View {
        #if DEBUG
        let _ = {
            print("[PRO UI DEBUG] PremiumPaywallView isPremiumUnlocked = \(storeManager.isPremiumUnlocked), hasLifetimePro = \(storeManager.hasLifetimePro), purchasedProductIDs = \(storeManager.purchasedProductIDs), instance = \(Unmanaged.passUnretained(storeManager).toOpaque())")
        }()
        #endif
        return NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // MARK: - Header Hero with Exclusive Premium Dog Skin
                    VStack(spacing: 12) {
                        ZStack(alignment: .bottomTrailing) {
                            Image("DogHeroHappy")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 96, height: 96)
                                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                                .shadow(color: Color.orange.opacity(0.35), radius: 8, y: 4)
                            
                            PremiumBadge()
                                .offset(x: 6, y: 6)
                        }
                        .padding(.top, 10)
                        
                        Text(LocaleHelper.isEnglish ? "Master Your Hydration!" : "成功化身飲水達人！")
                            .font(.title2.weight(.black))
                            .foregroundStyle(.primary)
                            .multilineTextAlignment(.center)
                        
                        Text(LocaleHelper.isEnglish ? "Unlock full countryside dogs, scenic fields, and advanced hydration tracking." : "解鎖所有田園夥伴、四季自然景致與進階飲水統計。")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    
                    // MARK: - Feature Highlights
                    VStack(spacing: 14) {
                        featureRow(icon: "dog.fill", title: LocaleHelper.isEnglish ? "More Countryside Dogs" : "更多田園犬", desc: LocaleHelper.isEnglish ? "Unlock exclusive breeds and legendary companions." : "解鎖專屬限定犬種與完整田園犬圖鑑。")
                        featureRow(icon: "leaf.fill", title: LocaleHelper.isEnglish ? "More Countryside Fields" : "更多田園場景", desc: LocaleHelper.isEnglish ? "Experience tea mountains, bamboo groves, and snowy fields." : "暢遊茶山、竹林、金黃麥浪等四季自然風光。")
                        featureRow(icon: "cup.and.saucer.fill", title: LocaleHelper.isEnglish ? "More Beverages & Custom Drinks" : "更多飲品與自訂飲品", desc: LocaleHelper.isEnglish ? "Track specialty coffees, herbal teas, and unlimited custom recipes." : "支援各種茶飲咖啡與自訂專屬飲品。")
                        featureRow(icon: "chart.xyaxis.line", title: LocaleHelper.isEnglish ? "Full History & Advanced Stats" : "完整歷史資料與進階統計", desc: LocaleHelper.isEnglish ? "Access 30-day and lifetime hydration analysis with unlimited retroactive logs." : "查閱 30 天與終身趨勢分析，享無限制補打卡。")
                    }
                    .padding(18)
                    .background(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(AppTheme.cardSurface)
                    )
                    
                    // MARK: - Early Bird Banner
                    HStack(spacing: 8) {
                        Image(systemName: "sparkles")
                            .foregroundStyle(Color.orange)
                        Text(LocaleHelper.isEnglish ? "Early Bird Offer" : "早鳥優惠")
                            .font(.subheadline.weight(.heavy))
                            .foregroundStyle(Color.orange)
                        Text("·")
                            .foregroundStyle(Color.orange.opacity(0.6))
                        Text(LocaleHelper.isEnglish ? "Special Launch Pricing" : "限時早鳥特惠價")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(
                        Capsule()
                            .fill(Color.orange.opacity(0.12))
                    )
                    .accessibilityIdentifier("paywall_early_bird_banner")
                    
                    // MARK: - Pricing Options (Two-Choice Architecture: Lifetime PRO vs Annual PRO)
                    VStack(spacing: 12) {
                        // 1. Lifetime Option (🐕 Scheme A: One-time payment, No recurring fees)
                        let lifetimeBadge: String? = {
                            if storeManager.hasLifetimePro {
                                return LocaleHelper.isEnglish ? "Lifetime Unlocked" : "終身已解鎖"
                            }
                            return LocaleHelper.isEnglish ? "Early Bird · Pay Once" : "早鳥優惠 · 一次買斷"
                        }()
                        let lifetimeBullets: [String] = {
                            if storeManager.hasLifetimePro {
                                return [LocaleHelper.isEnglish ? "All PRO features permanently unlocked" : "所有 PRO 功能皆已永久解鎖"]
                            }
                            return [
                                LocaleHelper.isEnglish ? "Lifetime access · Pay once" : "終身使用，一次付費",
                                LocaleHelper.isEnglish ? "No recurring fees" : "無定期費用"
                            ]
                        }()
                        pricingCard(
                            id: StoreKitManager.lifetimeID,
                            icon: "🐕",
                            title: LocaleHelper.isEnglish ? "Lifetime PRO" : "一次買斷",
                            subtitle: LocaleHelper.isEnglish ? "One-time Purchase" : "Lifetime PRO",
                            badge: lifetimeBadge,
                            priceFallback: "NT$390",
                            isYearly: false,
                            bullets: lifetimeBullets
                        )
                        
                        // OR Divider
                        HStack(spacing: 12) {
                            Rectangle()
                                .fill(Color.secondary.opacity(0.25))
                                .frame(height: 1)
                            Text(LocaleHelper.isEnglish ? "OR" : "或")
                                .font(.caption.weight(.heavy))
                                .foregroundStyle(.secondary)
                            Rectangle()
                                .fill(Color.secondary.opacity(0.25))
                                .frame(height: 1)
                        }
                        .padding(.vertical, 2)
                        
                        // 2. Annual Option (🌾 Scheme B: Auto-Renewable Subscription)
                        let yearlyProduct = storeManager.products.first(where: { $0.id == StoreKitManager.yearlyID })
                        let yearlyFallbackPrice = LocaleHelper.isEnglish ? "NT$290 / year" : "NT$290 / 年"
                        let yearlyDisplayPrice: String = {
                            if let p = yearlyProduct {
                                let suffix = LocaleHelper.isEnglish ? " / year" : " / 年"
                                return "\(p.displayPrice)\(suffix)"
                            }
                            return yearlyFallbackPrice
                        }()
                        let annualBadge: String? = {
                            if storeManager.hasLifetimePro { return nil }
                            if storeManager.activeSubscriptionID == StoreKitManager.annualID || storeManager.activeSubscriptionID == StoreKitManager.yearlyID {
                                return LocaleHelper.isEnglish ? "Current Plan" : "目前方案"
                            }
                            if let intro = yearlyProduct?.subscription?.introductoryOffer, intro.paymentMode == .freeTrial {
                                return LocaleHelper.isEnglish ? "3-Day Free Trial" : "3 天免費試用"
                            }
                            return LocaleHelper.isEnglish ? "Early Bird" : "早鳥優惠"
                        }()
                        let annualBullets: [String] = {
                            if storeManager.activeSubscriptionID == StoreKitManager.annualID || storeManager.activeSubscriptionID == StoreKitManager.yearlyID {
                                return [LocaleHelper.isEnglish ? "Active Annual Subscription" : "有效的年費 PRO 訂閱"]
                            }
                            var bullets: [String] = []
                            if let intro = yearlyProduct?.subscription?.introductoryOffer, intro.paymentMode == .freeTrial {
                                bullets.append(LocaleHelper.isEnglish ? "Includes 3-day free trial" : "含 3 天免費試用，隨時可取消")
                                bullets.append(LocaleHelper.isEnglish ? "Then \(yearlyDisplayPrice)" : "試用結束後 \(yearlyDisplayPrice)")
                            } else {
                                bullets.append(LocaleHelper.isEnglish ? "Early Bird Annual Subscription" : "早鳥年訂閱，自動續訂")
                                bullets.append(LocaleHelper.isEnglish ? "Auto-renews yearly · Cancel anytime" : "按年自動續訂，隨時可取消")
                            }
                            return bullets
                        }()
                        pricingCard(
                            id: StoreKitManager.yearlyID,
                            icon: "🌾",
                            title: LocaleHelper.isEnglish ? "Annual PRO" : "年訂閱",
                            subtitle: LocaleHelper.isEnglish ? "Annual Subscription" : "Annual PRO",
                            badge: annualBadge,
                            priceFallback: yearlyFallbackPrice,
                            isYearly: true,
                            bullets: annualBullets
                        )
                    }
                    
                    // MARK: - Purchase Action Button
                    Button {
                        handlePurchase()
                    } label: {
                        HStack(spacing: 8) {
                            if storeManager.isLoading {
                                ProgressView()
                                    .tint(.white)
                            } else if storeManager.hasLifetimePro {
                                Image(systemName: "checkmark.seal.fill")
                                Text(LocaleHelper.isEnglish ? "Lifetime Pro Already Unlocked" : "終身 PRO 已解鎖")
                                    .font(.headline.weight(.bold))
                            } else if storeManager.checkDuplicatePurchase(for: selectedProductID).isBlocked {
                                Image(systemName: "checkmark.circle.fill")
                                Text(LocaleHelper.isEnglish ? "Already Subscribed" : "已訂閱")
                                    .font(.headline.weight(.bold))
                            } else if selectedProductID == StoreKitManager.lifetimeID && (storeManager.activeSubscriptionID == StoreKitManager.annualID || storeManager.activeSubscriptionID == StoreKitManager.yearlyID) {
                                Image(systemName: "arrow.up.circle.fill")
                                Text(LocaleHelper.isEnglish ? "Upgrade to Lifetime PRO" : "升級至 Lifetime PRO")
                                    .font(.headline.weight(.bold))
                            } else if selectedProductID == StoreKitManager.lifetimeID {
                                Image(systemName: "sparkles")
                                Text(LocaleHelper.isEnglish ? "Unlock Lifetime PRO Now" : "立即解鎖 Lifetime PRO")
                                    .font(.headline.weight(.bold))
                            } else {
                                Image(systemName: "play.circle.fill")
                                Text(LocaleHelper.isEnglish ? "Start Early Bird Subscription" : "開始早鳥訂閱")
                                    .font(.headline.weight(.bold))
                            }
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(storeManager.hasLifetimePro ? AnyShapeStyle(Color.secondary.opacity(0.4)) : AnyShapeStyle(AppTheme.premiumGradient))
                                .shadow(color: storeManager.hasLifetimePro ? Color.clear : Color.orange.opacity(0.35), radius: 8, y: 4)
                        )
                    }
                    .accessibilityIdentifier("paywall_purchase_button")
                    .disabled(storeManager.isLoading || storeManager.hasLifetimePro)
                    
                    // MARK: - Subscription Terms & Cancellation Notice
                    VStack(spacing: 6) {
                        Text(LocalizedStringKey("paywall_subscription_terms_notice"))
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .lineSpacing(2)
                            .padding(.horizontal, 8)
                    }
                    
                    // MARK: - Restore Purchases & Legal Links
                    VStack(spacing: 10) {
                        Button {
                            showDogUnlockRules = true
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "pawprint.fill")
                                    .font(.caption2)
                                Text(LocaleHelper.isEnglish ? "View Pastoral Dog Unlock Rules" : "查看田園犬解鎖規則")
                                    .font(.footnote.weight(.semibold))
                            }
                            .foregroundStyle(AppTheme.paddyGreen)
                        }
                        .accessibilityIdentifier("paywall_dog_unlock_rules_button")
                        .padding(.vertical, 2)
                        
                        Button {
                            Task {
                                await storeManager.restorePurchases()
                                if storeManager.isPremiumUnlocked {
                                    alertTitle = String(localized: "settings_section_pro", defaultValue: "PRO")
                                    alertMessage = String(localized: "paywall_restore_success", defaultValue: "PRO access restored successfully!")
                                    showingAlert = true
                                    dismiss()
                                } else {
                                    alertTitle = String(localized: "settings_section_pro", defaultValue: "PRO")
                                    alertMessage = String(localized: "paywall_restore_none", defaultValue: "No valid purchase or subscription found.")
                                    showingAlert = true
                                }
                            }
                        } label: {
                            Text(LocalizedStringKey("paywall_restore_button"))
                        }
                        .accessibilityIdentifier("paywall_restore_button")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(.secondary)
                        
                        HStack(spacing: 14) {
                            Link(destination: URL(string: "https://chunchiech.github.io/FieldDogWater-Support/terms.html")!) {
                                Text(LocalizedStringKey("settings_terms_of_service"))
                                    .underline()
                            }
                            
                            Text("·")
                            
                            Button {
                                showPrivacyPolicy = true
                            } label: {
                                Text(LocalizedStringKey("settings_privacy_policy"))
                                    .underline()
                            }
                        }
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                    }
                    .padding(.top, 4)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .accessibilityIdentifier("Premium")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .alert(alertTitle.isEmpty ? String(localized: "settings_section_pro", defaultValue: "PRO") : alertTitle, isPresented: $showingAlert) {
                Button(LocalizedStringKey("btn_ok"), role: .cancel) { }
            } message: {
                Text(alertMessage)
            }
            .sheet(isPresented: $showPrivacyPolicy) {
                PrivacyPolicyView()
            }
            .sheet(isPresented: $showDogUnlockRules) {
                DogUnlockRulesView()
            }
            .onAppear {
                if storeManager.hasLifetimePro || selectedProductID.isEmpty {
                    selectedProductID = StoreKitManager.lifetimeID
                }
                print("[REAL PURCHASE] Paywall .onAppear, selectedProductID = \(selectedProductID), activeSub = \(String(describing: storeManager.activeSubscriptionID))")
            }
            .task {
                if storeManager.products.isEmpty {
                    await storeManager.loadProducts()
                }
                await storeManager.updatePurchasedProducts()
                if storeManager.hasLifetimePro || selectedProductID.isEmpty {
                    selectedProductID = StoreKitManager.lifetimeID
                }
                print("[REAL PURCHASE] Paywall .task completed, selectedProductID = \(selectedProductID), activeSub = \(String(describing: storeManager.activeSubscriptionID))")
            }
        }
    }
    
    private func featureRow(icon: String, title: String, desc: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.body.weight(.bold))
                .foregroundStyle(AppTheme.paddyGreen)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.primary)
                Text(desc)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private func pricingCard(id: String, icon: String, title: String, subtitle: String? = nil, badge: String?, priceFallback: String, isYearly: Bool = false, bullets: [String]) -> some View {
        let isSelected = selectedProductID == id
        let product = storeManager.products.first(where: { $0.id == id })
        let displayPrice: String = {
            if let p = product {
                if isYearly {
                    let suffix = LocaleHelper.isEnglish ? " / year" : " / 年"
                    return p.displayPrice.hasSuffix(suffix) ? p.displayPrice : "\(p.displayPrice)\(suffix)"
                } else {
                    return p.displayPrice
                }
            }
            return priceFallback
        }()
        
        return Button {
            AppHaptics.tap()
            selectedProductID = id
            print("[REAL PURCHASE] User selected plan card: id = \(id)")
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    Text(icon)
                        .font(.title3)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .font(.headline.weight(.heavy))
                            .foregroundStyle(.primary)
                        
                        if let subtitle = subtitle {
                            Text(subtitle)
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(AppTheme.paddyGreen)
                        }
                    }
                    
                    if let badge = badge {
                        Text(badge)
                            .font(.system(size: 11, weight: .bold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(AppTheme.freshSprout.opacity(0.2)))
                            .foregroundStyle(AppTheme.paddyGreen)
                    }
                    
                    Spacer()
                    
                    Text(displayPrice)
                        .font(.title3.weight(.heavy))
                        .foregroundStyle(isSelected ? AppTheme.paddyGreen : .primary)
                    
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.title3)
                        .foregroundStyle(isSelected ? AppTheme.paddyGreen : Color(uiColor: .tertiaryLabel))
                }
                
                VStack(alignment: .leading, spacing: 3) {
                    ForEach(bullets, id: \.self) { bullet in
                        HStack(spacing: 6) {
                            Circle()
                                .fill(isSelected ? AppTheme.paddyGreen : Color.secondary.opacity(0.6))
                                .frame(width: 4, height: 4)
                            Text(bullet)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(AppTheme.cardSurface)
                    .shadow(color: Color.black.opacity(0.04), radius: 6, y: 2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(isSelected ? AppTheme.paddyGreen : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("paywall_pricing_card_\(id)")
    }
    
    private func handlePurchase() {
        print("[ANNUAL DEBUG] purchase started")
        print("[ANNUAL DEBUG] selected product.id = \(selectedProductID)")
        print("[REAL PURCHASE] handlePurchase button tapped. Current selectedProductID = \(selectedProductID)")
        let duplicateStatus = storeManager.checkDuplicatePurchase(for: selectedProductID)
        if duplicateStatus.isBlocked {
            print("[REAL PURCHASE] purchase blocked by checkDuplicatePurchase: \(duplicateStatus)")
            print("[StoreKit DEBUG] Paywall handlePurchase blocked duplicate purchase: \(duplicateStatus)")
            alertTitle = duplicateStatus.alertTitle
            alertMessage = duplicateStatus.alertMessage
            showingAlert = true
            return
        }
        
        Task {
            if storeManager.products.isEmpty {
                await storeManager.loadProducts()
            }
            
            guard let product = storeManager.products.first(where: { $0.id == selectedProductID }) else {
                print("[REAL PURCHASE] Product not found in storeManager.products! selectedProductID = \(selectedProductID). Available: \(storeManager.products.map { $0.id })")
                print("[StoreKit DEBUG] Product \(selectedProductID) not in storeManager.products. Available: \(storeManager.products.map { $0.id })")
                alertTitle = String(localized: "settings_section_pro")
                alertMessage = String(localized: "store_err_product_not_found", defaultValue: "Subscription product not found.")
                showingAlert = true
                return
            }
            
            print("[REAL PURCHASE] Passing product to purchase(): id = \(product.id), name = \(product.displayName), price = \(product.displayPrice)")
            
            do {
                let success = try await storeManager.purchase(product)
                print("[StoreKit DEBUG] Paywall handlePurchase purchase completed: success=\(success), isPremiumUnlocked=\(storeManager.isPremiumUnlocked)")
                if success || storeManager.isPremiumUnlocked {
                    dismiss()
                }
            } catch {
                if let storeErr = error as? StoreError, storeErr == .userCancelled {
                    print("[StoreKit DEBUG] User cancelled purchase")
                    return
                }
                alertTitle = String(localized: "settings_section_pro")
                alertMessage = error.localizedDescription
                showingAlert = true
            }
        }
    }
}
