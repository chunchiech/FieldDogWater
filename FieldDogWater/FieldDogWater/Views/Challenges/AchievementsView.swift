//
//  AchievementsView.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public struct AchievementsView: View {
    @ObservedObject var viewModel: HydrationViewModel
    @ObservedObject var storeManager = StoreKitManager.shared
    @Environment(\.dismiss) private var dismiss
    
    public init(viewModel: HydrationViewModel, storeManager: StoreKitManager = .shared) {
        self.viewModel = viewModel
        self.storeManager = storeManager
    }
    
    private var pastoralAchievements: [Achievement] {
        AchievementCatalog.pastoralAchievements
    }
    
    private var completedCount: Int {
        pastoralAchievements.filter { viewModel.isAchievementCompleted($0.id) }.count
    }
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // MARK: - Header Overview Card ("已完成 X / 8")
                    headerCard
                    
                    // MARK: - Achievements List
                    LazyVStack(spacing: 12) {
                        ForEach(pastoralAchievements) { ach in
                            achievementRow(for: ach)
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 16)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle(LocaleHelper.isEnglish ? "🏆 Achievements" : "🏆 成就")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(LocalizedStringKey("btn_done")) {
                        dismiss()
                    }
                }
            }
            .onAppear {
                viewModel.checkAchievements()
            }
        }
    }
    
    // MARK: - Header Card
    
    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(LocaleHelper.isEnglish ? "🏆 Achievements" : "🏆 成就")
                        .font(.title2.weight(.black))
                        .foregroundStyle(.primary)
                    
                    Text(LocaleHelper.isEnglish ? "Completed \(completedCount) / 8" : "已完成 \(completedCount) / 8")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(AppTheme.paddyGreen)
                }
                
                Spacer()
                
                ZStack {
                    Circle()
                        .fill(AppTheme.riceGold.opacity(0.18))
                        .frame(width: 52, height: 52)
                    
                    Image(systemName: "medal.fill")
                        .font(.title2)
                        .foregroundStyle(AppTheme.riceGold)
                }
            }
            
            // Progress Bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color(.tertiarySystemFill))
                        .frame(height: 8)
                    
                    Capsule()
                        .fill(AppTheme.paddyGradient)
                        .frame(width: max(0, min(geo.size.width, geo.size.width * CGFloat(Double(completedCount) / 8.0))), height: 8)
                }
            }
            .frame(height: 8)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(AppTheme.cardSurface)
                .shadow(color: Color.black.opacity(0.04), radius: 8, y: 3)
        )
    }
    
    // MARK: - Achievement Row
    
    private func achievementRow(for ach: Achievement) -> some View {
        let (current, target, isCompleted) = viewModel.progress(for: ach)
        
        return HStack(spacing: 14) {
            // Icon
            ZStack {
                Circle()
                    .fill(isCompleted ? AppTheme.riceGold.opacity(0.18) : Color(.tertiarySystemFill).opacity(0.5))
                    .frame(width: 50, height: 50)
                
                Image(systemName: ach.icon)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(isCompleted ? AppTheme.riceGold : Color.gray.opacity(0.6))
            }
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(ach.displayName)
                        .font(.headline.weight(.bold))
                        .foregroundStyle(isCompleted ? Color.primary : Color.secondary)
                    
                    Spacer()
                    
                    if isCompleted {
                        Text(LocaleHelper.isEnglish ? "✅ Completed" : "✅ 已完成")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(AppTheme.paddyGreen)
                    } else {
                        Text("🔒")
                            .font(.caption)
                    }
                }
                
                Text(ach.displayDescription)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                
                // Progress / Reward Status
                if isCompleted {
                    if ach.rewardDog {
                        Text(LocaleHelper.isEnglish ? "🐕 Countryside Companion Adopted" : "🐕 已獲得一位田園夥伴")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(AppTheme.waterBlue)
                            .padding(.top, 1)
                    }
                } else {
                    HStack(spacing: 6) {
                        Text(LocaleHelper.isEnglish ? "Progress: \(current) / \(target)" : "進度：\(current) / \(target)")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.secondary)
                        
                        GeometryReader { barGeo in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(Color(.tertiarySystemFill))
                                    .frame(height: 5)
                                
                                Capsule()
                                    .fill(AppTheme.waterBlue)
                                    .frame(width: max(0, min(barGeo.size.width, barGeo.size.width * CGFloat(Double(current) / Double(max(1, target))))), height: 5)
                            }
                        }
                        .frame(height: 5)
                    }
                    .padding(.top, 2)
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(AppTheme.cardSurface)
                .shadow(color: Color.black.opacity(0.03), radius: 5, y: 2)
        )
        .accessibilityIdentifier("achievement_row_\(ach.id)")
    }
}
