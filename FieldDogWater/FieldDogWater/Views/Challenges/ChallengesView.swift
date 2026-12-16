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
                    title: String(localized: "challenges_nav_title"),
                    subtitle: String(localized: "app_tagline"),
                    icon: "flag.checkered"
                ) {
                    Text(LocalizedStringKey("app_tagline"))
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
                                    Text(challenge.displayName)
                                        .font(.headline.weight(.bold))
                                    
                                    if isLocked {
                                        PremiumBadge()
                                    }
                                }
                                
                                Text("\(challenge.durationDays) Days · \(challenge.displayRewardBadge)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            
                            Spacer()
                        }
                        
                        Text(challenge.displayDescription)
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
                                Text(String.localizedStringWithFormat(String(localized: "unit_challenge_days_format"), Int(progress * Double(challenge.durationDays)), challenge.durationDays))
                                    .font(.caption2.weight(.medium))
                                    .foregroundStyle(.secondary)
                                
                                Spacer()
                                
                                if progress >= 1.0 {
                                    Text(LocalizedStringKey("challenge_completed"))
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
        .navigationTitle(LocalizedStringKey("challenges_nav_title"))
    }
    
    private func progressForChallenge(_ challenge: Challenge) -> Double {
        let streak = Double(viewModel.currentStreak)
        return min(1.0, streak / Double(challenge.durationDays))
    }
}
