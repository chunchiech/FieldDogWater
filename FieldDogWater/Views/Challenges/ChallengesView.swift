//
//  ChallengesView.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public struct ChallengesView: View {
    @ObservedObject var viewModel: HydrationViewModel
    @ObservedObject var storeManager = StoreKitManager.shared
    
    @State private var selectedChallenge: Challenge? = nil
    
    public var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                // Header overview
                CountrysideHeaderCard(
                    title: "飲水習慣挑戰",
                    subtitle: "解鎖限定狗狗與徽章",
                    icon: "flag.checkered"
                ) {
                    Text("參與飲水打卡挑戰，堅持規律補水，不僅能讓身體充滿活力，還能解鎖稀有田野犬與專屬成就徽章！")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                // Challenges List
                ForEach(ChallengeCatalog.allChallenges) { challenge in
                    let isLocked = challenge.premiumRequired && !storeManager.isPremiumUnlocked
                    let progress = progressForChallenge(challenge)
                    
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(Color(hex: challenge.colorHex).opacity(0.15))
                                    .frame(width: 48, height: 48)
                                
                                Image(systemName: challenge.icon)
                                    .font(.title3.weight(.bold))
                                    .foregroundStyle(Color(hex: challenge.colorHex))
                            }
                            
                            VStack(alignment: .leading, spacing: 2) {
                                HStack {
                                    Text(challenge.name)
                                        .font(.headline.weight(.bold))
                                    
                                    if isLocked {
                                        PremiumBadge()
                                    }
                                }
                                
                                Text("\(challenge.durationDays) 天挑戰 · \(challenge.rewardBadge)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            
                            Spacer()
                        }
                        
                        Text(challenge.description)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        
                        // Progress Bar
                        VStack(alignment: .leading, spacing: 4) {
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Capsule()
                                        .fill(Color(uiColor: .tertiarySystemFill))
                                        .frame(height: 8)
                                    
                                    Capsule()
                                        .fill(Color(hex: challenge.colorHex))
                                        .frame(width: geo.size.width * min(1.0, progress), height: 8)
                                }
                            }
                            .frame(height: 8)
                            
                            HStack {
                                Text("進度：\(Int(progress * Double(challenge.durationDays))) / \(challenge.durationDays) 天")
                                    .font(.caption2.weight(.medium))
                                    .foregroundStyle(.secondary)
                                
                                Spacer()
                                
                                if progress >= 1.0 {
                                    Text("✓ 已達成")
                                        .font(.caption2.weight(.bold))
                                        .foregroundStyle(AppTheme.paddyGreen)
                                }
                            }
                        }
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(AppTheme.cardSurface)
                            .shadow(color: Color.black.opacity(0.04), radius: 6, y: 2)
                    )
                    .onTapGesture {
                        if isLocked {
                            AppHaptics.warning()
                            viewModel.showPaywallSheet = true
                        }
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("飲水挑戰")
    }
    
    private func progressForChallenge(_ challenge: Challenge) -> Double {
        let streak = Double(viewModel.currentStreak)
        return min(1.0, streak / Double(challenge.durationDays))
    }
}
