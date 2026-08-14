//
//  WaterWaveShape.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public struct WaveShape: Shape {
    public var progress: Double
    public var waveHeight: Double
    public var phase: Double
    
    public var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(progress, phase) }
        set {
            progress = newValue.first
            phase = newValue.second
        }
    }
    
    public func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        let currentHeight = height * (1.0 - max(0.0, min(1.0, progress)))
        
        path.move(to: CGPoint(x: 0, y: height))
        path.addLine(to: CGPoint(x: 0, y: currentHeight))
        
        let wavelength = width
        for x in stride(from: 0, through: width, by: 2) {
            let relativeX = x / wavelength
            let sine = sin(relativeX * 2 * .pi + phase)
            let y = currentHeight + sine * waveHeight
            path.addLine(to: CGPoint(x: x, y: y))
        }
        
        path.addLine(to: CGPoint(x: width, y: height))
        path.closeSubpath()
        return path
    }
}

public struct AnimatedWaterWaveView: View {
    public let progress: Double
    @State private var phase: Double = 0.0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    public var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            let currentPhase = reduceMotion ? 0.0 : time * 2.5
            
            ZStack {
                WaveShape(progress: progress, waveHeight: 7, phase: currentPhase + .pi)
                    .fill(AppTheme.waterLight.opacity(0.45))
                
                WaveShape(progress: progress, waveHeight: 9, phase: currentPhase)
                    .fill(AppTheme.waterGradient.opacity(0.85))
            }
        }
    }
}
