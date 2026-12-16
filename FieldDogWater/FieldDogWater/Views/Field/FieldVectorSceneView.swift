//
//  FieldVectorSceneView.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public struct FieldVectorSceneView: View {
    public let scene: FieldScene
    public let stage: FieldStage
    public var progress: Double = 0.5
    public var height: CGFloat = 220
    
    @State private var windPhase: Double = 0.0
    @State private var sunRotation: Double = 0.0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    public init(
        scene: FieldScene = FieldCatalog.defaultField,
        stage: FieldStage = .growingPlants,
        progress: Double = 0.5,
        height: CGFloat = 220
    ) {
        self.scene = scene
        self.stage = stage
        self.progress = progress
        self.height = height
    }
    
    public var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            
            ZStack {
                // Sky & Atmosphere
                skyBackground(w: w, h: h)
                
                // Distant Hills / Mountains
                distantHills(w: w, h: h)
                
                // Sun or Moon & Clouds
                sunAndClouds(w: w, h: h)
                
                // Ground & Field Base
                fieldGround(w: w, h: h)
                
                // Glistening Water Stream / Paddy Water (stages >= 20%)
                if stage != .wasteland {
                    waterStream(w: w, h: h)
                }
                
                // Vegetation & Crops based on stage
                vegetationLayer(w: w, h: h)
                
                // Stage 100% Celebration (Sunbeams / Rainbow / Sparkles)
                if stage == .lushParadise {
                    celebrationLayer(w: w, h: h)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 6)
        }
        .frame(height: height)
        .onAppear {
            if !reduceMotion {
                withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) {
                    windPhase = 1.0
                }
                withAnimation(.linear(duration: 20.0).repeatForever(autoreverses: false)) {
                    sunRotation = 360.0
                }
            }
        }
    }
    
    // MARK: - Sky Background
    
    private func skyBackground(w: CGFloat, h: CGFloat) -> some View {
        LinearGradient(
            colors: [
                Color(hex: scene.skyColorHex),
                Color(hex: scene.skyColorHex).opacity(0.6),
                Color.white.opacity(0.3)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }
    
    // MARK: - Sun & Clouds
    
    private func sunAndClouds(w: CGFloat, h: CGFloat) -> some View {
        ZStack {
            // Sun
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color(red: 1.0, green: 0.92, blue: 0.5), Color(red: 1.0, green: 0.7, blue: 0.3)],
                        center: .center,
                        startRadius: 5,
                        endRadius: 28
                    )
                )
                .frame(width: 44, height: 44)
                .position(x: w * 0.82, y: h * 0.22)
            
            // Soft Clouds
            cloudShape
                .fill(Color.white.opacity(0.85))
                .frame(width: 70, height: 26)
                .position(x: w * 0.25, y: h * 0.18)
            
            cloudShape
                .fill(Color.white.opacity(0.70))
                .frame(width: 50, height: 20)
                .position(x: w * 0.65, y: h * 0.28)
        }
    }
    
    private var cloudShape: some Shape {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
    }
    
    // MARK: - Distant Hills
    
    private func distantHills(w: CGFloat, h: CGFloat) -> some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: h * 0.55))
            path.addQuadCurve(to: CGPoint(x: w * 0.45, y: h * 0.50), control: CGPoint(x: w * 0.20, y: h * 0.42))
            path.addQuadCurve(to: CGPoint(x: w, y: h * 0.58), control: CGPoint(x: w * 0.75, y: h * 0.46))
            path.addLine(to: CGPoint(x: w, y: h))
            path.addLine(to: CGPoint(x: 0, y: h))
            path.closeSubpath()
        }
        .fill(
            LinearGradient(
                colors: [
                    Color(hex: scene.groundColorHex).opacity(0.4),
                    Color(hex: scene.groundColorHex).opacity(0.6)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
    
    // MARK: - Field Ground
    
    private func fieldGround(w: CGFloat, h: CGFloat) -> some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: h * 0.62))
            path.addQuadCurve(to: CGPoint(x: w * 0.55, y: h * 0.58), control: CGPoint(x: w * 0.25, y: h * 0.65))
            path.addQuadCurve(to: CGPoint(x: w, y: h * 0.64), control: CGPoint(x: w * 0.80, y: h * 0.55))
            path.addLine(to: CGPoint(x: w, y: h))
            path.addLine(to: CGPoint(x: 0, y: h))
            path.closeSubpath()
        }
        .fill(
            LinearGradient(
                colors: groundGradientColors(),
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
    
    private func groundGradientColors() -> [Color] {
        switch stage {
        case .wasteland:
            return [Color(red: 0.72, green: 0.55, blue: 0.38), Color(red: 0.55, green: 0.40, blue: 0.28)]
        case .tinySprouts:
            return [Color(red: 0.60, green: 0.68, blue: 0.35), Color(red: 0.45, green: 0.55, blue: 0.25)]
        case .growingPlants, .ricePaddy:
            return [Color(hex: scene.groundColorHex), Color(hex: scene.groundColorHex).opacity(0.85)]
        case .nearComplete, .lushParadise:
            return [Color(hex: scene.groundColorHex), AppTheme.freshSprout]
        }
    }
    
    // MARK: - Water Stream
    
    private func waterStream(w: CGFloat, h: CGFloat) -> some View {
        Path { path in
            path.move(to: CGPoint(x: w * 0.35, y: h * 0.62))
            path.addQuadCurve(to: CGPoint(x: w * 0.50, y: h), control: CGPoint(x: w * 0.42, y: h * 0.80))
            path.addLine(to: CGPoint(x: w * 0.65, y: h))
            path.addQuadCurve(to: CGPoint(x: w * 0.42, y: h * 0.62), control: CGPoint(x: w * 0.55, y: h * 0.80))
            path.closeSubpath()
        }
        .fill(
            LinearGradient(
                colors: [AppTheme.waterLight.opacity(0.6), AppTheme.waterBlue.opacity(0.8)],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
    
    // MARK: - Vegetation & Crops Layer
    
    @ViewBuilder
    private func vegetationLayer(w: CGFloat, h: CGFloat) -> some View {
        switch stage {
        case .wasteland:
            // Cracked dry soil marks
            HStack(spacing: 30) {
                dryCrack
                dryCrack
                dryCrack
            }
            .position(x: w * 0.5, y: h * 0.78)
            
        case .tinySprouts:
            // Small green sprouts emerging
            HStack(spacing: 24) {
                sproutItem
                sproutItem
                sproutItem
                sproutItem
                sproutItem
            }
            .position(x: w * 0.5, y: h * 0.75)
            
        case .growingPlants:
            // Lush plants & flowers
            HStack(spacing: 20) {
                growingCropItem(isGolden: false)
                flowerItem
                growingCropItem(isGolden: false)
                flowerItem
                growingCropItem(isGolden: false)
                flowerItem
            }
            .position(x: w * 0.5, y: h * 0.74)
            
        case .ricePaddy:
            // Tall rice stalks waving
            HStack(spacing: 16) {
                ForEach(0..<8) { _ in
                    riceStalkItem(isGolden: false)
                }
            }
            .position(x: w * 0.5, y: h * 0.72)
            
        case .nearComplete:
            // Rice stalks turning golden
            HStack(spacing: 14) {
                ForEach(0..<9) { i in
                    riceStalkItem(isGolden: i % 2 == 0)
                }
            }
            .position(x: w * 0.5, y: h * 0.70)
            
        case .lushParadise:
            // Full golden harvest & blooming paradise
            ZStack {
                HStack(spacing: 12) {
                    ForEach(0..<10) { _ in
                        riceStalkItem(isGolden: true)
                    }
                }
                .position(x: w * 0.5, y: h * 0.70)
                
                // Butterflies & sparkling dots
                HStack(spacing: 40) {
                    butterflyIcon(color: .orange)
                        .offset(y: -15 * windPhase)
                    butterflyIcon(color: .pink)
                        .offset(y: 10 * windPhase)
                }
                .position(x: w * 0.5, y: h * 0.45)
            }
        }
    }
    
    private var dryCrack: some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: 10, y: 8))
            path.addLine(to: CGPoint(x: 18, y: 4))
        }
        .stroke(Color.black.opacity(0.25), lineWidth: 1.5)
        .frame(width: 20, height: 10)
    }
    
    private var sproutItem: some View {
        HStack(spacing: -2) {
            Circle()
                .fill(AppTheme.freshSprout)
                .frame(width: 7, height: 10)
                .rotationEffect(.degrees(-25))
            Circle()
                .fill(AppTheme.paddyGreen)
                .frame(width: 7, height: 10)
                .rotationEffect(.degrees(25))
        }
    }
    
    private func growingCropItem(isGolden: Bool) -> some View {
        VStack(spacing: -3) {
            Circle()
                .fill(isGolden ? AppTheme.riceGold : AppTheme.freshSprout)
                .frame(width: 10, height: 14)
            Rectangle()
                .fill(AppTheme.paddyGreen)
                .frame(width: 2, height: 16)
        }
        .rotationEffect(.degrees(windPhase * 6 - 3))
    }
    
    private var flowerItem: some View {
        Image(systemName: "camera.macro")
            .font(.system(size: 14))
            .foregroundStyle(Color.pink.opacity(0.85))
    }
    
    private func riceStalkItem(isGolden: Bool) -> some View {
        VStack(spacing: -4) {
            // Rice ear
            HStack(spacing: -2) {
                Capsule()
                    .fill(isGolden ? AppTheme.riceGold : AppTheme.freshSprout)
                    .frame(width: 5, height: 12)
                    .rotationEffect(.degrees(-18))
                Capsule()
                    .fill(isGolden ? AppTheme.riceGold : AppTheme.paddyGreen)
                    .frame(width: 5, height: 12)
                    .rotationEffect(.degrees(18))
            }
            // Stem
            Rectangle()
                .fill(isGolden ? AppTheme.wheatWarm : AppTheme.paddyGreen)
                .frame(width: 2.5, height: 26)
        }
        .rotationEffect(.degrees(windPhase * 8 - 4))
    }
    
    private func butterflyIcon(color: Color) -> some View {
        Image(systemName: "sparkles")
            .font(.system(size: 14, weight: .bold))
            .foregroundStyle(color)
    }
    
    // MARK: - Celebration Layer (100% Paradise)
    
    private func celebrationLayer(w: CGFloat, h: CGFloat) -> some View {
        ZStack {
            // Golden shimmer border
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [AppTheme.riceGold.opacity(0.7), Color.clear, AppTheme.freshSprout.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 2.5
                )
            
            // Celebration Badge
            HStack(spacing: 5) {
                Image(systemName: "sun.max.fill")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AppTheme.riceGold)
                Text(String(localized: "field_harvest_day", defaultValue: "Harvest Day"))
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.primary)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(
                Capsule()
                    .fill(.ultraThinMaterial)
                    .shadow(radius: 4)
            )
            .position(x: w * 0.5, y: h * 0.16)
        }
    }
}
