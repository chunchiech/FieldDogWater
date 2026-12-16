//
//  DogUnlockRulesView.swift
//  FieldDogWater
//
//  Created by Antigravity on 2026/10/5.
//

import SwiftUI

public struct DogUnlockRulesView: View {
    @Environment(\.dismiss) private var dismiss
    
    public init() {}
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                DogUnlockRulesContentView()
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
                    .accessibilityIdentifier("dog_unlock_rules_dismiss_button")
                }
            }
        }
        .accessibilityIdentifier("dog_unlock_rules_view")
    }
}

public struct DogUnlockRulesContentView: View {
    public init() {}
    
    public var body: some View {
        VStack(spacing: 20) {
            // MARK: - Header Banner
            VStack(spacing: 8) {
                Image(systemName: "pawprint.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(AppTheme.paddyGreen)
                    .padding(.top, 8)
                
                Text(LocaleHelper.isEnglish ? "🐕 Pastoral Dog Unlock Rules" : "🐕 田園犬解鎖規則")
                    .font(.title2.weight(.black))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.center)
                    .accessibilityIdentifier("dog_unlock_rules_header_title")
                
                Text(LocaleHelper.isEnglish ? "Official Guide to Dog Collection & PRO Entitlements" : "田園犬收集機制與 PRO 權益正式說明")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.bottom, 4)
            
            // MARK: - SECTION 1: Free Players
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 8) {
                    Text("🐶")
                        .font(.title3)
                    Text(LocaleHelper.isEnglish ? "Free Players" : "免費玩家")
                        .font(.headline.weight(.heavy))
                        .foregroundStyle(.primary)
                    Spacer()
                    Text(LocaleHelper.isEnglish ? "Daily Habit Rewards" : "日常養成")
                        .font(.caption2.weight(.bold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(AppTheme.paddyGreen.opacity(0.15)))
                        .foregroundStyle(AppTheme.paddyGreen)
                }
                
                Divider()
                
                ruleRow(
                    icon: "🐶",
                    title: LocaleHelper.isEnglish ? "Little White" : "小白",
                    desc: LocaleHelper.isEnglish ? "Accompanies you from the very first use." : "首次使用即可陪伴你。"
                )
                
                Divider()
                
                ruleRow(
                    icon: "💧",
                    title: LocaleHelper.isEnglish ? "Hydration Goal Unlock" : "飲水達標可以解鎖田園犬",
                    desc: LocaleHelper.isEnglish ? "Unlock 1 pastoral dog for every 3 daily hydration goals completed." : "每累積 3 天飲水達標，即可解鎖 1 隻田園犬。"
                )
                
                Divider()
                
                ruleRow(
                    icon: "🏆",
                    title: LocaleHelper.isEnglish ? "Achievement Unlock" : "完成成就可以解鎖田園犬",
                    desc: LocaleHelper.isEnglish ? "Complete specific achievements to also unlock pastoral dogs." : "完成特定成就，也可以解鎖田園犬。"
                )
                
                Divider()
                
                ruleRow(
                    icon: "🔒",
                    title: LocaleHelper.isEnglish ? "Permanently Retained" : "已解鎖的田園犬永久保留",
                    desc: LocaleHelper.isEnglish ? "Pastoral dogs obtained via hydration goals or achievements are permanently retained." : "透過飲水達標或成就取得的田園犬，永久保留。"
                )
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(AppTheme.cardSurface)
                    .shadow(color: Color.black.opacity(0.04), radius: 6, y: 2)
            )
            .accessibilityIdentifier("dog_unlock_rules_section_free")
            
            // MARK: - SECTION 2: PRO Players
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 8) {
                    Text("⭐")
                        .font(.title3)
                    Text(LocaleHelper.isEnglish ? "PRO Players" : "PRO 玩家")
                        .font(.headline.weight(.heavy))
                        .foregroundStyle(.primary)
                    Spacer()
                    Text("Annual PRO / Lifetime PRO")
                        .font(.caption2.weight(.black))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(Color.orange.opacity(0.18)))
                        .foregroundStyle(Color.orange)
                }
                
                Text(LocaleHelper.isEnglish ? "Annual PRO / Lifetime PRO:" : "Annual PRO / Lifetime PRO：")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.primary)
                
                Divider()
                
                ruleRow(
                    icon: "🐕",
                    title: LocaleHelper.isEnglish ? "Immediately Unlock All Pastoral Dogs" : "立即解鎖全部田園犬",
                    desc: LocaleHelper.isEnglish ? "No need to wait for hydration goals or achievements. Enjoy immediate access to all countryside dogs." : "不需要等待飲水達標，也不需要成就解鎖，立即解鎖全部田園犬。"
                )
                
                Divider()
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text("🌾")
                            .font(.subheadline)
                        Text("Annual PRO")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.primary)
                    }
                    Text(LocaleHelper.isEnglish
                         ? "All pastoral dogs are available during an active PRO subscription. After subscription expires, dogs not acquired through free progress will be locked again."
                         : "PRO 訂閱有效期間，可使用全部田園犬。訂閱到期後，未透過免費進度取得的犬隻會重新鎖定。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineSpacing(2)
                }
                
                Divider()
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text("🐕")
                            .font(.subheadline)
                        Text("Lifetime PRO")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.primary)
                    }
                    Text(LocaleHelper.isEnglish
                         ? "Permanently unlock all pastoral dogs upon one-time purchase."
                         : "買斷後永久解鎖全部田園犬。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineSpacing(2)
                }
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(AppTheme.cardSurface)
                    .shadow(color: Color.black.opacity(0.04), radius: 6, y: 2)
            )
            .accessibilityIdentifier("dog_unlock_rules_section_pro")
            
            // MARK: - SECTION 3: Xiao Fu the Corgi
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 8) {
                    Text("✨")
                        .font(.title3)
                    Text(LocaleHelper.isEnglish ? "Xiao Fu the Corgi" : "柯基小福")
                        .font(.headline.weight(.heavy))
                        .foregroundStyle(.primary)
                    Spacer()
                    Text(LocaleHelper.isEnglish ? "3D Collectible" : "3D 收藏")
                        .font(.caption2.weight(.bold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(Color.purple.opacity(0.15)))
                        .foregroundStyle(Color.purple)
                }
                
                Divider()
                
                ruleRow(
                    icon: "🐕",
                    title: LocaleHelper.isEnglish ? "Free 3D Special Showcase Dog" : "免費 3D 特別展示犬",
                    desc: LocaleHelper.isEnglish
                        ? "Xiao Fu the Corgi is not included in the pastoral dogs pool, is provided for free, and is not exclusive to PRO."
                        : "柯基小福不計入田園犬解鎖池，免費提供使用，不屬於 PRO 專屬內容。"
                )
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(AppTheme.cardSurface)
                    .shadow(color: Color.black.opacity(0.04), radius: 6, y: 2)
            )
            .accessibilityIdentifier("dog_unlock_rules_section_corgi")
            
            // MARK: - Footer Statement
            Text(LocaleHelper.isEnglish
                 ? "The above is the complete set of rules for pastoral dog unlocking and PRO benefits."
                 : "以上為田園犬解鎖與 PRO 權益的完整規則。")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.top, 8)
                .padding(.bottom, 24)
                .padding(.horizontal, 16)
                .accessibilityIdentifier("dog_unlock_rules_footer")
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
    }
    
    private func ruleRow(icon: String, title: String, desc: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text(icon)
                .font(.body)
                .frame(width: 22, alignment: .center)
            
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.primary)
                Text(desc)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    DogUnlockRulesView()
}
