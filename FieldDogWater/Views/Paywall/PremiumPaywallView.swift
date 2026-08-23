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
    
    @State private var selectedProductID: String = StoreKitManager.yearlyID
    @State private var showingAlert = false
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
                    
                    // MARK: - Pricing Options (Monthly / Yearly / Lifetime)
                    VStack(spacing: 12) {
                        // Yearly Option (Recommended / Best Value)
                        pricingCard(
                            id: StoreKitManager.yearlyID,
                            title: String(localized: "paywall_plan_yearly"),
                            badge: String(localized: "paywall_best_value_badge"),
                            priceFallback: "NT$ 690 / 年",
                            subText: String(localized: "paywall_yearly_subtext", defaultValue: "每年自動續訂，可隨時取消")
                        )
                        
                        // Monthly Option
                        pricingCard(
                            id: StoreKitManager.monthlyID,
                            title: String(localized: "paywall_plan_monthly"),
                            badge: nil,
                            priceFallback: "NT$ 90 / 月",
                            subText: String(localized: "paywall_monthly_subtext", defaultValue: "每月自動續訂，可隨時取消")
                        )
                        
                        // Lifetime Option
                        pricingCard(
                            id: StoreKitManager.lifetimeID,
                            title: String(localized: "paywall_plan_lifetime"),
                            badge: String(localized: "paywall_lifetime_badge"),
                            priceFallback: "NT$ 1,690",
                            subText: String(localized: "paywall_lifetime_subtext", defaultValue: "一次性買斷，終身享有所有功能")
                        )
                    }
                    
                    // MARK: - Purchase Action Button
                    Button {
                        handlePurchase()
                    } label: {
                        HStack {
                            if storeManager.isLoading {
                                ProgressView()
                                    .tint(.white)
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
                                .fill(AppTheme.premiumGradient)
                                .shadow(color: Color.orange.opacity(0.35), radius: 8, y: 4)
                        )
                    }
                    .accessibilityIdentifier("paywall_purchase_button")
                    .disabled(storeManager.isLoading)
                    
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
                                    alertMessage = String(localized: "paywall_restore_success", defaultValue: "PRO 權限已成功恢復！")
                                    showingAlert = true
                                    dismiss()
                                } else {
                                    alertMessage = String(localized: "paywall_restore_none", defaultValue: "未找到有效的購買或訂閱紀錄。")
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
                            Link(destination: URL(string: "https://fielddogwater.app/terms")!) {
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
            .alert(LocalizedStringKey("settings_section_pro"), isPresented: $showingAlert) {
                Button(LocalizedStringKey("btn_confirm"), role: .cancel) { }
            } message: {
                Text(alertMessage)
            }
            .sheet(isPresented: $showPrivacyPolicy) {
                PrivacyPolicyView()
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
        guard let product = storeManager.products.first(where: { $0.id == selectedProductID }) else {
            #if DEBUG
            storeManager.setDebugPremiumState(unlocked: true)
            alertMessage = String(localized: "paywall_debug_unlocked", defaultValue: "PRO 已解鎖 (測試模式)")
            showingAlert = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                dismiss()
            }
            #else
            alertMessage = String(localized: "paywall_connecting_store", defaultValue: "正在連線至 App Store...")
            showingAlert = true
            #endif
            return
        }
        
        Task {
            do {
                let success = try await storeManager.purchase(product)
                if success {
                    dismiss()
                }
            } catch {
                alertMessage = error.localizedDescription
                showingAlert = true
            }
        }
    }
}
