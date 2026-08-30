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
    
    @State private var selectedProductID: String = StoreKitManager.annualID
    @State private var showingAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var showPrivacyPolicy = false
    
    public var body: some View {
        NavigationStack {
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
                        
                        Text(LocalizedStringKey("paywall_headline"))
                            .font(.title2.weight(.black))
                            .foregroundStyle(.primary)
                            .multilineTextAlignment(.center)
                        
                        Text(LocalizedStringKey("paywall_subheadline"))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    
                    // MARK: - Feature Highlights
                    VStack(spacing: 14) {
                        featureRow(icon: "dog.fill", title: String(localized: "paywall_feature_dogs"), desc: String(localized: "paywall_feature_dogs_desc"))
                        featureRow(icon: "leaf.fill", title: String(localized: "paywall_feature_fields"), desc: String(localized: "paywall_feature_fields_desc"))
                        featureRow(icon: "cup.and.saucer.fill", title: String(localized: "paywall_feature_drinks"), desc: String(localized: "paywall_feature_drinks_desc"))
                        featureRow(icon: "chart.xyaxis.line", title: String(localized: "paywall_feature_stats"), desc: String(localized: "paywall_feature_stats_desc"))
                    }
                    .padding(18)
                    .background(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(AppTheme.cardSurface)
                    )
                    
                    // MARK: - Pricing Options (Monthly / Annual / Lifetime)
                    VStack(spacing: 12) {
                        // Annual Option (Recommended / Best Value)
                        let annualBadge: String? = {
                            if storeManager.hasLifetimePro { return nil }
                            if storeManager.activeSubscriptionID == StoreKitManager.annualID || storeManager.activeSubscriptionID == StoreKitManager.yearlyID {
                                return String(localized: "paywall_current_plan_badge", defaultValue: "Current Plan")
                            }
                            if storeManager.activeSubscriptionID == StoreKitManager.monthlyID {
                                return String(localized: "paywall_upgrade_annual_badge", defaultValue: "Upgrade to Annual")
                            }
                            return String(localized: "paywall_best_value_badge", defaultValue: "Best Value")
                        }()
                        let annualSubText: String = {
                            if storeManager.activeSubscriptionID == StoreKitManager.annualID || storeManager.activeSubscriptionID == StoreKitManager.yearlyID {
                                return String(localized: "paywall_active_annual_subtext", defaultValue: "Active Annual Subscription")
                            }
                            return String(localized: "paywall_yearly_subtext", defaultValue: "Auto-renews yearly, cancel anytime")
                        }()
                        pricingCard(
                            id: StoreKitManager.annualID,
                            title: String(localized: "paywall_plan_yearly", defaultValue: "Annual Pro"),
                            badge: annualBadge,
                            priceFallback: "NT$ 690 / yr",
                            subText: annualSubText
                        )
                        
                        // Monthly Option
                        let monthlyBadge: String? = {
                            if storeManager.hasLifetimePro { return nil }
                            if storeManager.activeSubscriptionID == StoreKitManager.monthlyID {
                                return String(localized: "paywall_current_plan_badge", defaultValue: "Current Plan")
                            }
                            if storeManager.activeSubscriptionID == StoreKitManager.annualID || storeManager.activeSubscriptionID == StoreKitManager.yearlyID {
                                return String(localized: "paywall_downgrade_monthly_badge", defaultValue: "Downgrade to Monthly")
                            }
                            return nil
                        }()
                        let monthlySubText: String = {
                            if storeManager.activeSubscriptionID == StoreKitManager.monthlyID {
                                return String(localized: "paywall_active_monthly_subtext", defaultValue: "Active Monthly Subscription")
                            }
                            if storeManager.activeSubscriptionID == StoreKitManager.annualID || storeManager.activeSubscriptionID == StoreKitManager.yearlyID {
                                return String(localized: "paywall_downgrade_monthly_subtext", defaultValue: "Takes effect after current billing cycle")
                            }
                            return String(localized: "paywall_monthly_subtext", defaultValue: "Auto-renews monthly, cancel anytime")
                        }()
                        pricingCard(
                            id: StoreKitManager.monthlyID,
                            title: String(localized: "paywall_plan_monthly", defaultValue: "Monthly Pro"),
                            badge: monthlyBadge,
                            priceFallback: "NT$ 90 / mo",
                            subText: monthlySubText
                        )
                        
                        // Lifetime Option
                        let lifetimeBadge: String? = {
                            if storeManager.hasLifetimePro {
                                return String(localized: "paywall_lifetime_unlocked_badge", defaultValue: "Lifetime Unlocked")
                            }
                            return String(localized: "paywall_lifetime_badge", defaultValue: "Lifetime")
                        }()
                        let lifetimeSubText: String = {
                            if storeManager.hasLifetimePro {
                                return String(localized: "paywall_lifetime_owned_subtext", defaultValue: "All PRO features permanently unlocked")
                            }
                            return String(localized: "paywall_lifetime_subtext", defaultValue: "One-time purchase, lifetime access to all features")
                        }()
                        pricingCard(
                            id: StoreKitManager.lifetimeID,
                            title: String(localized: "paywall_plan_lifetime", defaultValue: "Lifetime Pro"),
                            badge: lifetimeBadge,
                            priceFallback: "NT$ 1,690",
                            subText: lifetimeSubText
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
                                Text(String(localized: "paywall_btn_lifetime_unlocked", defaultValue: "Lifetime Pro Already Unlocked"))
                                    .font(.headline.weight(.bold))
                            } else if storeManager.checkDuplicatePurchase(for: selectedProductID).isBlocked {
                                Image(systemName: "checkmark.circle.fill")
                                Text(String(localized: "paywall_already_subscribed_title", defaultValue: "Already Subscribed"))
                                    .font(.headline.weight(.bold))
                            } else if selectedProductID == StoreKitManager.annualID && storeManager.activeSubscriptionID == StoreKitManager.monthlyID {
                                Image(systemName: "arrow.up.circle.fill")
                                Text(String(localized: "paywall_btn_upgrade_annual", defaultValue: "Upgrade to Annual"))
                                    .font(.headline.weight(.bold))
                            } else if selectedProductID == StoreKitManager.monthlyID && (storeManager.activeSubscriptionID == StoreKitManager.annualID || storeManager.activeSubscriptionID == StoreKitManager.yearlyID) {
                                Image(systemName: "arrow.down.circle.fill")
                                Text(String(localized: "paywall_btn_downgrade_monthly", defaultValue: "Downgrade to Monthly"))
                                    .font(.headline.weight(.bold))
                            } else {
                                Text(LocalizedStringKey("paywall_subscribe_button"))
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
            .onAppear {
                if storeManager.hasLifetimePro {
                    selectedProductID = StoreKitManager.lifetimeID
                } else if let activeID = storeManager.activeSubscriptionID {
                    selectedProductID = activeID
                }
            }
            .task {
                if storeManager.products.isEmpty {
                    await storeManager.loadProducts()
                }
                await storeManager.updatePurchasedProducts()
                if storeManager.hasLifetimePro {
                    selectedProductID = StoreKitManager.lifetimeID
                } else if let activeID = storeManager.activeSubscriptionID {
                    selectedProductID = activeID
                }
            }
            .onChange(of: storeManager.isPremiumUnlocked) { _, isUnlocked in
                if isUnlocked {
                    print("[StoreKit DEBUG] Paywall observed isPremiumUnlocked == true, auto-dismissing paywall.")
                    dismiss()
                }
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
    
    private func pricingCard(id: String, title: String, badge: String?, priceFallback: String, subText: String) -> some View {
        let isSelected = selectedProductID == id
        let product = storeManager.products.first(where: { $0.id == id })
        let displayPrice = product?.displayPrice ?? priceFallback
        
        return Button {
            AppHaptics.tap()
            selectedProductID = id
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(title)
                            .font(.headline.weight(.bold))
                            .foregroundStyle(.primary)
                        
                        if let badge = badge {
                            Text(badge)
                                .font(.system(size: 10, weight: .bold))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Capsule().fill(AppTheme.freshSprout.opacity(0.2)))
                                .foregroundStyle(AppTheme.paddyGreen)
                        }
                    }
                    
                    Text(subText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text(displayPrice)
                        .font(.headline.weight(.black))
                        .foregroundStyle(isSelected ? AppTheme.paddyGreen : .primary)
                }
                
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? AppTheme.paddyGreen : Color(uiColor: .tertiaryLabel))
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
        let duplicateStatus = storeManager.checkDuplicatePurchase(for: selectedProductID)
        if duplicateStatus.isBlocked {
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
                print("[StoreKit DEBUG] Product \(selectedProductID) not in storeManager.products. Available: \(storeManager.products.map { $0.id })")
                alertTitle = String(localized: "settings_section_pro")
                alertMessage = String(localized: "store_err_product_not_found", defaultValue: "Subscription product not found.")
                showingAlert = true
                return
            }
            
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
