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
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // MARK: - Header Hero
                    VStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(AppTheme.premiumGradient.opacity(0.2))
                                .frame(width: 90, height: 90)
                            
                            Image(systemName: "crown.fill")
                                .font(.system(size: 44))
                                .foregroundStyle(AppTheme.premiumGradient)
                        }
                        .padding(.top, 10)
                        
                        Text("讓你的田野犬開始冒險")
                            .font(.title.weight(.black))
                            .foregroundStyle(.primary)
                            .multilineTextAlignment(.center)
                        
                        Text("解鎖更多狗狗、田野與喝水挑戰")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    
                    // MARK: - Feature Highlights
                    VStack(spacing: 14) {
                        featureRow(icon: "dog.fill", title: "100+ 隻中華田園犬", desc: "解鎖所有忠誠活潑的鄉村小狗與傳奇名犬")
                        featureRow(icon: "leaf.fill", title: "20+ 四季田野風光", desc: "梯田、花海、茶園、溪畔等豐富自然景緻")
                        featureRow(icon: "cup.and.saucer.fill", title: "150+ 飲品庫與自訂飲品", desc: "精確計算補水係數，打造專屬飲品配方")
                        featureRow(icon: "flag.checkered", title: "10+ 習慣養成挑戰", desc: "無糖週、低咖啡因、早鳥飲水與限定徽章")
                        featureRow(icon: "chart.xyaxis.line", title: "進階統計與歷史編輯", desc: "30天與全歷史趨勢、飲水紀錄修改與刪除")
                        featureRow(icon: "applewatch", title: "小組件與手錶進階連動", desc: "桌面 Widget 與 Apple Watch 即時打卡")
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
                            title: "年費訂閱",
                            badge: "最划算 (推薦)",
                            priceFallback: "NT$ 690 / 年",
                            subText: "平均每月僅約 NT$ 58"
                        )
                        
                        // Monthly Option
                        pricingCard(
                            id: StoreKitManager.monthlyID,
                            title: "月費訂閱",
                            badge: nil,
                            priceFallback: "NT$ 90 / 月",
                            subText: "按月自動續訂，隨時可取消"
                        )
                        
                        // Lifetime Option
                        pricingCard(
                            id: StoreKitManager.lifetimeID,
                            title: "終生買斷",
                            badge: "一次買斷",
                            priceFallback: "NT$ 1,690",
                            subText: "永久享受所有目前與未來更新"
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
                                Text("立即升級 田野犬 PRO")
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
                    .disabled(storeManager.isLoading)
                    
                    // MARK: - Restore Purchases & Legal Links
                    VStack(spacing: 8) {
                        Button("恢復已購買的項目") {
                            Task {
                                await storeManager.restorePurchases()
                                if storeManager.isPremiumUnlocked {
                                    alertMessage = "已成功恢復您的 PRO 權限！"
                                    showingAlert = true
                                    dismiss()
                                } else {
                                    alertMessage = "未找到有效的購買紀錄。"
                                    showingAlert = true
                                }
                            }
                        }
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        
                        HStack(spacing: 16) {
                            Link("服務條款 (Terms)", destination: URL(string: "https://fielddogwater.app/terms")!)
                            Text("·")
                            Link("隱私權政策 (Privacy)", destination: URL(string: "https://fielddogwater.app/privacy")!)
                        }
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                    }
                    .padding(.top, 8)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
            .background(AppTheme.background.ignoresSafeArea())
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
            .alert("訂閱提示", isPresented: $showingAlert) {
                Button("確定", role: .cancel) { }
            } message: {
                Text(alertMessage)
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
    }
    
    private func handlePurchase() {
        guard let product = storeManager.products.first(where: { $0.id == selectedProductID }) else {
            // If in Xcode simulator without loaded storekit product, handle gracefully
            #if DEBUG
            storeManager.setDebugPremiumState(unlocked: true)
            alertMessage = "模擬器環境已啟用 PRO 測試！"
            showingAlert = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                dismiss()
            }
            #else
            alertMessage = "正在連線 App Store，請稍後重試。"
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
