//
//  PremiumBadge.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public struct PremiumBadge: View {
    public var body: some View {
        HStack(spacing: 3) {
            Image(systemName: "crown.fill")
                .font(.system(size: 9, weight: .bold))
            Text("PRO")
                .font(.system(size: 10, weight: .heavy, design: .rounded))
        }
        .padding(.horizontal, 7)
        .padding(.vertical, 3)
        .foregroundStyle(.white)
        .background(
            Capsule()
                .fill(AppTheme.premiumGradient)
                .shadow(color: Color.orange.opacity(0.3), radius: 3, x: 0, y: 1)
        )
    }
}

public struct RarityTagView: View {
    public let rarity: DogRarity
    
    public var body: some View {
        HStack(spacing: 3) {
            Image(systemName: rarity.icon)
                .font(.system(size: 8, weight: .bold))
            Text(rarity.rawValue)
                .font(.system(size: 10, weight: .semibold))
        }
        .padding(.horizontal, 7)
        .padding(.vertical, 3)
        .foregroundStyle(rarity.badgeColor)
        .background(
            Capsule()
                .fill(rarity.badgeColor.opacity(0.12))
        )
    }
}
