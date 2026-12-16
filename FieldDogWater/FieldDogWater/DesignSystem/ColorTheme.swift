//
//  ColorTheme.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

/// Warm, natural color palette inspired by Chinese rural landscapes, dogs, water, and paddy fields.
public struct AppTheme {
    // Brand Naturals
    public static let paddyGreen = Color(red: 0.22, green: 0.58, blue: 0.35)
    public static let freshSprout = Color(red: 0.42, green: 0.74, blue: 0.46)
    public static let riceGold = Color(red: 0.92, green: 0.73, blue: 0.28)
    public static let wheatWarm = Color(red: 0.96, green: 0.86, blue: 0.65)
    
    // Water & Sky
    public static let waterBlue = Color(red: 0.20, green: 0.60, blue: 0.86)
    public static let waterDeep = Color(red: 0.12, green: 0.42, blue: 0.68)
    public static let waterLight = Color(red: 0.82, green: 0.92, blue: 0.98)
    public static let streamCyan = Color(red: 0.25, green: 0.72, blue: 0.78)
    
    // Earth & Dog Coats
    public static let dogYellow = Color(red: 0.88, green: 0.62, blue: 0.28)
    public static let dogTan = Color(red: 0.78, green: 0.52, blue: 0.24)
    public static let dogBlack = Color(red: 0.18, green: 0.18, blue: 0.20)
    public static let dogWhite = Color(red: 0.96, green: 0.95, blue: 0.92)
    public static let earthBrown = Color(red: 0.55, green: 0.38, blue: 0.24)
    public static let terracotta = Color(red: 0.84, green: 0.45, blue: 0.32)
    
    // Backgrounds & Cards
    public static let background = Color(uiColor: .systemGroupedBackground)
    public static let secondaryBackground = Color(uiColor: .secondarySystemGroupedBackground)
    public static let tertiaryBackground = Color(uiColor: .tertiarySystemGroupedBackground)
    public static let cardSurface = Color(uiColor: .secondarySystemBackground)
    
    // Gradients
    public static let waterGradient = LinearGradient(
        colors: [waterBlue, streamCyan],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    public static let paddyGradient = LinearGradient(
        colors: [freshSprout, paddyGreen],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    public static let sunriseGradient = LinearGradient(
        colors: [Color(red: 1.0, green: 0.78, blue: 0.55), Color(red: 0.98, green: 0.60, blue: 0.45)],
        startPoint: .top,
        endPoint: .bottom
    )
    
    public static let premiumGradient = LinearGradient(
        colors: [Color(red: 0.95, green: 0.75, blue: 0.25), Color(red: 0.85, green: 0.55, blue: 0.15)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

public struct AppHaptics {
    public static func tap() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
    
    public static func waterPoured() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred(intensity: 0.8)
    }
    
    public static func goalReached() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
    
    public static func success() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
    
    public static func warning() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.warning)
    }
}
