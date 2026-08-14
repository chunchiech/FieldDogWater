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
    
    public var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                // Header overview
                let unlockedCount = viewModel.unlockedAchievements.count
                let totalCount = AchievementCatalog.allAchievements.count
                
                CountrysideHeaderCard(
                    title: String(localized: "achievements_nav_title"),
                    subtitle: String.localizedStringWithFormat(String(localized: "unit_unlocked_count_format"), unlockedCount, totalCount),
                    icon: "medal.fill"
                ) {
                    VStack(alignment: .leading, spacing: 8) {
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(Color(uiColor: .tertiarySystemFill))
                                    .frame(height: 10)
                                
                                Capsule()
                                    .fill(AppTheme.premiumGradient)
                                    .frame(width: geo.size.width * (Double(unlockedCount) / Double(max(1, totalCount))), height: 10)
                            }
                        }
                        .frame(height: 10)
                        
                        Text(LocalizedStringKey("app_tagline"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                
                // Badges Grid
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 14) {
                    ForEach(AchievementCatalog.allAchievements) { ach in
                        let isUnlocked = viewModel.unlockedAchievements.contains { $0.achievementID == ach.id }
                        let isLockedPro = ach.premiumRequired && !storeManager.isPremiumUnlocked
                        
                        VStack(spacing: 10) {
                            ZStack(alignment: .topTrailing) {
                                Circle()
                                    .fill(isUnlocked ? AppTheme.riceGold.opacity(0.18) : Color(uiColor: .tertiarySystemFill).opacity(0.5))
                                    .frame(width: 60, height: 60)
                                    .overlay(
                                        Image(systemName: ach.icon)
                                            .font(.title2.weight(.bold))
                                            .foregroundStyle(isUnlocked ? AppTheme.riceGold : Color.gray.opacity(0.6))
                                    )
                                
                                if isLockedPro {
                                    PremiumBadge()
                                        .offset(x: 8, y: -4)
                                } else if isUnlocked {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.caption)
                                        .foregroundStyle(AppTheme.freshSprout)
                                        .offset(x: 4, y: -4)
                                }
                            }
                            
                            VStack(spacing: 3) {
                                Text(ach.displayName)
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(isUnlocked ? Color.primary : Color.secondary)
                                    .lineLimit(1)
                                
                                Text(ach.displayDescription)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                                    .multilineTextAlignment(.center)
                                    .lineLimit(2)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(14)
                        .background(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(AppTheme.cardSurface)
                                .shadow(color: Color.black.opacity(0.03), radius: 5, y: 2)
                        )
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle(LocalizedStringKey("achievements_nav_title"))
    }
}
