//
//  PrivacyPolicyView.swift
//  FieldDogWater
//
//  Created by Antigravity on 2026/8/15.
//

import SwiftUI

public struct PrivacyPolicyView: View {
    @Environment(\.dismiss) private var dismiss
    
    public init() {}
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header Banner
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 10) {
                            Image(systemName: "hand.raised.fill")
                                .font(.title2)
                                .foregroundStyle(AppTheme.paddyGreen)
                            Text(LocalizedStringKey("privacy_policy_title"))
                                .font(.title2.weight(.black))
                        }
                        
                        Text(LocalizedStringKey("privacy_policy_last_updated"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.bottom, 4)
                    
                    // Section 1: Overview
                    privacyCard(
                        icon: "shield.lefthalf.filled",
                        iconColor: AppTheme.paddyGreen,
                        title: String(localized: "privacy_section_overview_title"),
                        content: String(localized: "privacy_section_overview_body")
                    )
                    
                    // Section 2: Local Data & Storage
                    privacyCard(
                        icon: "internaldrive.fill",
                        iconColor: AppTheme.waterBlue,
                        title: String(localized: "privacy_section_storage_title"),
                        content: String(localized: "privacy_section_storage_body")
                    )
                    
                    // Section 3: HealthKit
                    privacyCard(
                        icon: "heart.fill",
                        iconColor: Color.pink,
                        title: String(localized: "privacy_section_healthkit_title"),
                        content: String(localized: "privacy_section_healthkit_body")
                    )
                    
                    // Section 4: Notifications
                    privacyCard(
                        icon: "bell.badge.fill",
                        iconColor: AppTheme.riceGold,
                        title: String(localized: "privacy_section_notifications_title"),
                        content: String(localized: "privacy_section_notifications_body")
                    )
                    
                    // Section 5: StoreKit & Purchases
                    privacyCard(
                        icon: "crown.fill",
                        iconColor: Color.orange,
                        title: String(localized: "privacy_section_storekit_title"),
                        content: String(localized: "privacy_section_storekit_body")
                    )
                    
                    // Section 6: No Tracking & No Third-Party SDKs
                    privacyCard(
                        icon: "lock.shield.fill",
                        iconColor: AppTheme.paddyGreen,
                        title: String(localized: "privacy_section_tracking_title"),
                        content: String(localized: "privacy_section_tracking_body")
                    )
                    
                    // Section 7: Data Retention & Deletion
                    privacyCard(
                        icon: "trash.fill",
                        iconColor: Color.red,
                        title: String(localized: "privacy_section_deletion_title"),
                        content: String(localized: "privacy_section_deletion_body")
                    )
                    
                    // Section 8: Developer Contact
                    privacyCard(
                        icon: "envelope.fill",
                        iconColor: AppTheme.waterBlue,
                        title: String(localized: "privacy_section_contact_title"),
                        content: String(localized: "privacy_section_contact_body")
                    )
                }
                .padding(20)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle(LocalizedStringKey("privacy_policy_nav_title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(LocalizedStringKey("btn_done")) {
                        dismiss()
                    }
                    .font(.headline)
                    .foregroundStyle(AppTheme.paddyGreen)
                }
            }
        }
    }
    
    private func privacyCard(icon: String, iconColor: Color, title: String, content: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.headline)
                    .foregroundStyle(iconColor)
                    .frame(width: 24)
                
                Text(title)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.primary)
            }
            
            Text(content)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .lineSpacing(3)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(AppTheme.cardSurface)
                .shadow(color: Color.black.opacity(0.03), radius: 4, y: 2)
        )
    }
}

#Preview {
    PrivacyPolicyView()
}
