//
//  WaterProgressView.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public struct WaterProgressCircleView: View {
    public let progress: Double
    public let currentML: Double
    public let goalML: Double
    public var unit: VolumeUnit = .ml
    public var size: CGFloat = 220
    
    public init(
        progress: Double,
        currentML: Double,
        goalML: Double,
        unit: VolumeUnit = .ml,
        size: CGFloat = 220
    ) {
        self.progress = progress
        self.currentML = currentML
        self.goalML = goalML
        self.unit = unit
        self.size = size
    }
    
    public var body: some View {
        ZStack {
            // Background track
            Circle()
                .stroke(AppTheme.waterLight.opacity(0.4), lineWidth: 16)
                .frame(width: size, height: size)
            
            // Masked Wave Tank interior
            Circle()
                .fill(Color(uiColor: .secondarySystemBackground))
                .frame(width: size - 32, height: size - 32)
                .overlay(
                    AnimatedWaterWaveView(progress: progress)
                        .clipShape(Circle())
                )
            
            // Progress Ring Outline
            Circle()
                .trim(from: 0.0, to: min(1.0, progress))
                .stroke(
                    AngularGradient(
                        colors: [AppTheme.waterBlue, AppTheme.freshSprout, AppTheme.riceGold, AppTheme.waterBlue],
                        center: .center,
                        startAngle: .degrees(-90),
                        endAngle: .degrees(270)
                    ),
                    style: StrokeStyle(lineWidth: 16, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .frame(width: size, height: size)
                .shadow(color: AppTheme.waterBlue.opacity(0.3), radius: 6, x: 0, y: 3)
            
            // Center Metrics
            VStack(spacing: 4) {
                Text(unit.format(ml: currentML, includeUnit: false))
                    .font(.system(size: 38, weight: .black, design: .rounded))
                    .foregroundStyle(Color.primary)
                    .contentTransition(.numericText())
                
                Text("/ \(unit.format(ml: goalML, includeUnit: true))")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
                
                HStack(spacing: 4) {
                    Image(systemName: "drop.fill")
                        .font(.caption2)
                    Text("\(Int((progress * 100).rounded()))%")
                        .font(.caption.weight(.bold))
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(
                    Capsule()
                        .fill(progress >= 1.0 ? AppTheme.freshSprout : AppTheme.waterBlue)
                )
                .foregroundStyle(.white)
                .shadow(radius: 2)
            }
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(LocalizedStringKey("accessibility_water_progress"))
        .accessibilityValue("\(unit.format(ml: currentML)) of \(unit.format(ml: goalML)), \(Int((progress * 100).rounded())) percent")
    }
}
