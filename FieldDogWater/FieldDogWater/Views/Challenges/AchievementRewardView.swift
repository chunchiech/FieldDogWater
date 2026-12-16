//
//  AchievementRewardView.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/9/28.
//

import SwiftUI

public struct AchievementRewardView: View {
    public let reward: AchievementReward
    @ObservedObject var viewModel: HydrationViewModel
    @Environment(\.dismiss) private var dismiss
    
    public init(reward: AchievementReward, viewModel: HydrationViewModel) {
        self.reward = reward
        self.viewModel = viewModel
    }
    
    public var body: some View {
        ZStack {
            // Warm pastoral backdrop
            AppTheme.background
                .ignoresSafeArea()
            
            // Soft radiant sunbeam glow behind dog
            RadialGradient(
                colors: [AppTheme.riceGold.opacity(0.3), Color.clear],
                center: .center,
                startRadius: 20,
                endRadius: 220
            )
            .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Spacer()
                
                // MARK: - Trophy & Achievement Badge
                VStack(spacing: 10) {
                    ZStack {
                        Circle()
                            .fill(AppTheme.riceGold.opacity(0.18))
                            .frame(width: 80, height: 80)
                        
                        Image(systemName: "trophy.fill")
                            .font(.system(size: 38))
                            .foregroundStyle(AppTheme.riceGold)
                    }
                    
                    Text(LocaleHelper.isEnglish ? "Achievement Completed!" : "🏆 成就完成！")
                        .font(.title2.weight(.black))
                        .foregroundStyle(.primary)
                    
                    Text("「\(reward.achievement.displayName)」")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(AppTheme.paddyGreen)
                }
                
                // MARK: - Dog Illustration or All Collected State
                if let dog = reward.rewardDog {
                    VStack(spacing: 14) {
                        Text(LocaleHelper.isEnglish ? "You made a new countryside companion!" : "你獲得了一位新的田園夥伴！")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        
                        // Dog Visual Avatar
                        DogVisualView(dog: dog, mood: .cheerful, size: 140)
                            .padding(.vertical, 8)
                            .shadow(color: Color.black.opacity(0.08), radius: 10, y: 6)
                        
                        VStack(spacing: 6) {
                            HStack(spacing: 6) {
                                Text(dog.name)
                                    .font(.title.weight(.black))
                                    .foregroundStyle(.primary)
                                
                                Text(dog.rarity.title)
                                    .font(.caption2.weight(.bold))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(Capsule().fill(AppTheme.freshSprout.opacity(0.25)))
                                    .foregroundStyle(AppTheme.paddyGreen)
                            }
                            
                            Text(dog.displayDescription)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 24)
                                .lineLimit(2)
                        }
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(AppTheme.cardSurface)
                            .shadow(color: Color.black.opacity(0.06), radius: 12, y: 4)
                    )
                    .padding(.horizontal, 24)
                } else {
                    // All free dogs collected state
                    VStack(spacing: 14) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 48))
                            .foregroundStyle(AppTheme.riceGold)
                            .padding(.top, 10)
                        
                        Text(LocaleHelper.isEnglish ? "All Pastoral Dogs Collected! 🎉" : "🎉 你已經收集全部免費田園犬！")
                            .font(.title3.weight(.black))
                            .foregroundStyle(.primary)
                        
                        Text(LocaleHelper.isEnglish 
                            ? "Your countryside sanctuary is full of life and joy. Thank you for faithfully drinking water every day!"
                            : "你的田園裡已經熱鬧非凡，所有免費田園犬都已來到身邊！感謝你每天用心補水照顧牠們！")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 16)
                            .padding(.bottom, 10)
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(AppTheme.cardSurface)
                            .shadow(color: Color.black.opacity(0.06), radius: 12, y: 4)
                    )
                    .padding(.horizontal, 24)
                }
                
                Spacer()
                
                // MARK: - Action Button
                Button {
                    AppHaptics.goalReached()
                    viewModel.dismissAchievementReward()
                    dismiss()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: reward.rewardDog != nil ? "heart.fill" : "checkmark")
                        Text(reward.rewardDog != nil 
                            ? (LocaleHelper.isEnglish ? "Welcome Home" : "收留牠 ❤️") 
                            : (LocaleHelper.isEnglish ? "Awesome!" : "太棒了！"))
                    }
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(AppTheme.paddyGreen)
                    )
                    .shadow(color: AppTheme.paddyGreen.opacity(0.4), radius: 8, y: 4)
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 24)
                .accessibilityIdentifier("achievement_reward_confirm_button")
            }
        }
    }
}
