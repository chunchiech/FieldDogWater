//
//  DogVectorArtView.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public struct DogVectorArtView: View {
    public let dog: Dog
    public let mood: DogMood
    public var size: CGFloat = 160
    public var isAnimated: Bool = true
    
    @State private var tailAngle: Double = 0.0
    @State private var breatheOffset: CGFloat = 0.0
    @State private var blink: Bool = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    public init(
        dog: Dog,
        mood: DogMood = .cheerful,
        size: CGFloat = 160,
        isAnimated: Bool = true
    ) {
        self.dog = dog
        self.mood = mood
        self.size = size
        self.isAnimated = isAnimated
    }
    
    public var body: some View {
        ZStack {
            // Glow effect for fully hydrated mood
            if mood == .fullyHydrated {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [AppTheme.riceGold.opacity(0.4), Color.clear],
                            center: .center,
                            startRadius: size * 0.2,
                            endRadius: size * 0.65
                        )
                    )
                    .frame(width: size * 1.3, height: size * 1.3)
                    .scaleEffect(reduceMotion ? 1.0 : (breatheOffset > 0 ? 1.05 : 0.95))
            }
            
            // Tail
            tailView
                .offset(x: size * 0.28, y: size * 0.12)
                .rotationEffect(.degrees(tailAngle), anchor: .bottomLeading)
            
            // Dog Body
            dogBodyView
                .offset(y: breatheOffset)
            
            // Dog Head & Face
            dogHeadView
                .offset(y: breatheOffset * 0.6)
            
            // Mood Sparkles & Accessories
            moodOverlays
        }
        .frame(width: size, height: size)
        .onAppear {
            setupAnimations()
        }
        .onChange(of: mood) { _, _ in
            setupAnimations()
        }
    }
    
    // MARK: - Tail View
    
    private var tailView: some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: size * 0.12))
            path.addQuadCurve(
                to: CGPoint(x: size * 0.18, y: -size * 0.08),
                control: CGPoint(x: size * 0.14, y: size * 0.06)
            )
            path.addQuadCurve(
                to: CGPoint(x: size * 0.04, y: size * 0.14),
                control: CGPoint(x: size * 0.12, y: 0)
            )
            path.closeSubpath()
        }
        .fill(
            LinearGradient(
                colors: [dog.coatColor.primaryColor, dog.coatColor.secondaryColor],
                startPoint: .bottomLeading,
                endPoint: .topTrailing
            )
        )
    }
    
    // MARK: - Dog Body View
    
    private var dogBodyView: some View {
        ZStack {
            // Main torso
            Ellipse()
                .fill(
                    LinearGradient(
                        colors: [dog.coatColor.primaryColor, dog.coatColor.primaryColor.opacity(0.9)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: size * 0.52, height: size * 0.44)
                .offset(y: size * 0.18)
            
            // Underbelly / Chest patch for bi-color or yellow-white
            if dog.coatColor == .yellowWhite || dog.coatColor == .spotted || dog.coatColor == .blackBack {
                Ellipse()
                    .fill(dog.coatColor.secondaryColor)
                    .frame(width: size * 0.32, height: size * 0.30)
                    .offset(y: size * 0.20)
            }
            
            // Front paws
            HStack(spacing: size * 0.14) {
                RoundedRectangle(cornerRadius: size * 0.05)
                    .fill(dog.coatColor == .yellowWhite ? dog.coatColor.secondaryColor : dog.coatColor.primaryColor)
                    .frame(width: size * 0.11, height: size * 0.16)
                
                RoundedRectangle(cornerRadius: size * 0.05)
                    .fill(dog.coatColor == .yellowWhite ? dog.coatColor.secondaryColor : dog.coatColor.primaryColor)
                    .frame(width: size * 0.11, height: size * 0.16)
            }
            .offset(y: size * 0.34)
            
            // Collar & Bell/Pendant
            ZStack {
                Capsule()
                    .fill(Color(hex: dog.collarColorHex))
                    .frame(width: size * 0.36, height: size * 0.06)
                
                Circle()
                    .fill(AppTheme.riceGold)
                    .frame(width: size * 0.08, height: size * 0.08)
                    .overlay(
                        Circle().stroke(Color.orange.opacity(0.6), lineWidth: 1)
                    )
                    .offset(y: size * 0.035)
            }
            .offset(y: size * 0.06)
        }
    }
    
    // MARK: - Dog Head & Face View
    
    private var dogHeadView: some View {
        ZStack {
            // Ears
            earsView
            
            // Head base
            Circle()
                .fill(
                    LinearGradient(
                        colors: [dog.coatColor.primaryColor, dog.coatColor.primaryColor.opacity(0.95)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: size * 0.48, height: size * 0.44)
                .offset(y: -size * 0.08)
            
            // Spotted patches if spotted dog
            if dog.coatColor == .spotted {
                Circle()
                    .fill(dog.coatColor.secondaryColor)
                    .frame(width: size * 0.16, height: size * 0.14)
                    .offset(x: -size * 0.10, y: -size * 0.14)
            }
            
            // Snout / Muzzle
            Ellipse()
                .fill(dog.coatColor == .yellowWhite || dog.coatColor == .cream ? dog.coatColor.secondaryColor : Color.white.opacity(0.85))
                .frame(width: size * 0.24, height: size * 0.18)
                .offset(y: -size * 0.04)
            
            // Nose
            Path { path in
                path.move(to: CGPoint(x: size * 0.46, y: size * 0.43))
                path.addLine(to: CGPoint(x: size * 0.54, y: size * 0.43))
                path.addLine(to: CGPoint(x: size * 0.50, y: size * 0.47))
                path.closeSubpath()
            }
            .fill(Color(red: 0.15, green: 0.12, blue: 0.12))
            
            // Mouth & Expression
            mouthView
                .offset(y: -size * 0.01)
            
            // Cheeks blush
            if mood == .cheerful || mood == .excited || mood == .fullyHydrated {
                HStack(spacing: size * 0.32) {
                    Circle()
                        .fill(Color.pink.opacity(0.35))
                        .frame(width: size * 0.08, height: size * 0.05)
                    
                    Circle()
                        .fill(Color.pink.opacity(0.35))
                        .frame(width: size * 0.08, height: size * 0.05)
                }
                .offset(y: -size * 0.05)
            }
            
            // Eyes
            eyesView
                .offset(y: -size * 0.12)
        }
    }
    
    // MARK: - Ears View
    
    private var earsView: some View {
        HStack(spacing: size * 0.22) {
            // Left Ear
            earShape(isLeft: true)
                .fill(dog.coatColor.primaryColor)
                .overlay(
                    earInnerShape(isLeft: true)
                        .fill(Color.pink.opacity(0.25))
                )
                .frame(width: size * 0.14, height: size * 0.20)
                .rotationEffect(earAngle(isLeft: true))
            
            // Right Ear
            earShape(isLeft: false)
                .fill(dog.coatColor.primaryColor)
                .overlay(
                    earInnerShape(isLeft: false)
                        .fill(Color.pink.opacity(0.25))
                )
                .frame(width: size * 0.14, height: size * 0.20)
                .rotationEffect(earAngle(isLeft: false))
        }
        .offset(y: -size * 0.20)
    }
    
    private func earAngle(isLeft: Bool) -> Angle {
        switch mood {
        case .veryThirsty:
            return .degrees(isLeft ? -35 : 35) // Droopy
        case .wakingUp:
            return .degrees(isLeft ? -20 : 20)
        case .energizing, .cheerful:
            return .degrees(isLeft ? -10 : 10)
        case .excited, .fullyHydrated:
            return .degrees(isLeft ? -5 : 5) // Perked up high
        }
    }
    
    private func earShape(isLeft: Bool) -> some Shape {
        switch dog.earType {
        case .prick:
            return AnyShape(PrickEarShape())
        case .floppy:
            return AnyShape(FloppyEarShape())
        case .semiPrick, .round:
            return AnyShape(SemiPrickEarShape())
        }
    }
    
    private func earInnerShape(isLeft: Bool) -> some Shape {
        switch dog.earType {
        case .prick:
            return AnyShape(PrickEarShape(scale: 0.6))
        case .floppy:
            return AnyShape(FloppyEarShape(scale: 0.6))
        case .semiPrick, .round:
            return AnyShape(SemiPrickEarShape(scale: 0.6))
        }
    }
    
    // MARK: - Eyes View
    
    private var eyesView: some View {
        HStack(spacing: size * 0.20) {
            eyeElement
            eyeElement
        }
    }
    
    @ViewBuilder
    private var eyeElement: some View {
        if blink {
            // Blinking line
            Capsule()
                .fill(Color.black.opacity(0.8))
                .frame(width: size * 0.07, height: size * 0.015)
        } else {
            switch mood {
            case .veryThirsty:
                // Sleepy droopy eye
                ZStack {
                    Circle()
                        .fill(Color.black.opacity(0.75))
                        .frame(width: size * 0.06, height: size * 0.05)
                    Circle()
                        .fill(Color.white)
                        .frame(width: size * 0.02, height: size * 0.02)
                        .offset(x: -1, y: -1)
                }
            case .wakingUp, .energizing:
                ZStack {
                    Circle()
                        .fill(Color(red: 0.12, green: 0.10, blue: 0.10))
                        .frame(width: size * 0.07, height: size * 0.07)
                    Circle()
                        .fill(Color.white)
                        .frame(width: size * 0.025, height: size * 0.025)
                        .offset(x: -size * 0.012, y: -size * 0.012)
                }
            case .cheerful, .excited, .fullyHydrated:
                // Sparkling happy eye
                ZStack {
                    Circle()
                        .fill(Color(red: 0.12, green: 0.10, blue: 0.10))
                        .frame(width: size * 0.08, height: size * 0.08)
                    Circle()
                        .fill(Color.white)
                        .frame(width: size * 0.03, height: size * 0.03)
                        .offset(x: -size * 0.015, y: -size * 0.015)
                    Circle()
                        .fill(Color.white)
                        .frame(width: size * 0.012, height: size * 0.012)
                        .offset(x: size * 0.015, y: size * 0.015)
                }
            }
        }
    }
    
    // MARK: - Mouth View
    
    @ViewBuilder
    private var mouthView: some View {
        switch mood {
        case .veryThirsty:
            // Slight sad curve
            Path { path in
                path.move(to: CGPoint(x: size * 0.46, y: size * 0.49))
                path.addQuadCurve(
                    to: CGPoint(x: size * 0.54, y: size * 0.49),
                    control: CGPoint(x: size * 0.50, y: size * 0.47)
                )
            }
            .stroke(Color.black.opacity(0.7), lineWidth: 2)
            
        case .wakingUp, .energizing:
            // Cute small smile 'w'
            HStack(spacing: 0) {
                Path { path in
                    path.move(to: CGPoint(x: size * 0.45, y: size * 0.48))
                    path.addQuadCurve(
                        to: CGPoint(x: size * 0.50, y: size * 0.50),
                        control: CGPoint(x: size * 0.47, y: size * 0.51)
                    )
                    path.addQuadCurve(
                        to: CGPoint(x: size * 0.55, y: size * 0.48),
                        control: CGPoint(x: size * 0.53, y: size * 0.51)
                    )
                }
                .stroke(Color.black.opacity(0.8), lineWidth: 2)
            }
            
        case .cheerful, .excited, .fullyHydrated:
            // Open mouth smile with pink tongue
            ZStack {
                Circle()
                    .trim(from: 0.0, to: 0.5)
                    .fill(Color(red: 0.4, green: 0.1, blue: 0.1))
                    .frame(width: size * 0.09, height: size * 0.09)
                
                // Cute pink tongue
                Circle()
                    .fill(Color(red: 0.98, green: 0.55, blue: 0.65))
                    .frame(width: size * 0.06, height: size * 0.06)
                    .offset(y: size * 0.02)
            }
        }
    }
    
    // MARK: - Mood Overlays
    
    @ViewBuilder
    private var moodOverlays: some View {
        switch mood {
        case .veryThirsty:
            // Thirsty drop
            Image(systemName: "drop")
                .font(.system(size: size * 0.12))
                .foregroundStyle(AppTheme.waterBlue.opacity(0.7))
                .offset(x: size * 0.28, y: -size * 0.18)
            
        case .cheerful:
            Image(systemName: "sparkle")
                .font(.system(size: size * 0.10, weight: .bold))
                .foregroundStyle(AppTheme.freshSprout)
                .offset(x: size * 0.30, y: -size * 0.22)
            
        case .excited:
            Image(systemName: "sparkles")
                .font(.system(size: size * 0.14, weight: .bold))
                .foregroundStyle(AppTheme.riceGold)
                .offset(x: size * 0.28, y: -size * 0.24)
            
        case .fullyHydrated:
            ZStack {
                Image(systemName: "crown.fill")
                    .font(.system(size: size * 0.15, weight: .bold))
                    .foregroundStyle(AppTheme.riceGold)
                    .offset(y: -size * 0.36)
                
                Image(systemName: "heart.fill")
                    .font(.system(size: size * 0.10))
                    .foregroundStyle(Color.pink)
                    .offset(x: size * 0.32, y: -size * 0.22)
            }
        default:
            EmptyView()
        }
    }
    
    // MARK: - Animation Setup
    
    private func setupAnimations() {
        guard isAnimated && !reduceMotion else { return }
        
        // Tail wagging animation
        let tailSpeed: Double
        let tailRange: Double
        switch mood {
        case .veryThirsty:
            tailSpeed = 1.2
            tailRange = 4
        case .wakingUp:
            tailSpeed = 0.8
            tailRange = 10
        case .energizing:
            tailSpeed = 0.5
            tailRange = 18
        case .cheerful:
            tailSpeed = 0.35
            tailRange = 25
        case .excited, .fullyHydrated:
            tailSpeed = 0.22
            tailRange = 32
        }
        
        withAnimation(.easeInOut(duration: tailSpeed).repeatForever(autoreverses: true)) {
            tailAngle = tailRange
        }
        
        // Gentle breathing animation
        withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
            breatheOffset = 2.5
        }
        
        // Natural blinking timer
        Timer.scheduledTimer(withTimeInterval: 4.0, repeats: true) { _ in
            withAnimation(.easeInOut(duration: 0.12)) {
                blink = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                withAnimation(.easeInOut(duration: 0.12)) {
                    blink = false
                }
            }
        }
    }
}

// MARK: - Ear Shapes

struct PrickEarShape: Shape {
    var scale: CGFloat = 1.0
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width * scale
        let h = rect.height * scale
        let cx = rect.midX
        let cy = rect.midY
        
        path.move(to: CGPoint(x: cx - w * 0.5, y: cy + h * 0.5))
        path.addLine(to: CGPoint(x: cx, y: cy - h * 0.5))
        path.addLine(to: CGPoint(x: cx + w * 0.5, y: cy + h * 0.5))
        path.closeSubpath()
        return path
    }
}

struct FloppyEarShape: Shape {
    var scale: CGFloat = 1.0
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width * scale
        let h = rect.height * scale
        let cx = rect.midX
        let cy = rect.midY
        
        path.move(to: CGPoint(x: cx - w * 0.4, y: cy - h * 0.5))
        path.addQuadCurve(to: CGPoint(x: cx + w * 0.4, y: cy + h * 0.5), control: CGPoint(x: cx + w * 0.6, y: cy))
        path.addQuadCurve(to: CGPoint(x: cx - w * 0.4, y: cy - h * 0.5), control: CGPoint(x: cx - w * 0.6, y: cy))
        path.closeSubpath()
        return path
    }
}

struct SemiPrickEarShape: Shape {
    var scale: CGFloat = 1.0
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width * scale
        let h = rect.height * scale
        let cx = rect.midX
        let cy = rect.midY
        
        path.move(to: CGPoint(x: cx - w * 0.5, y: cy + h * 0.5))
        path.addLine(to: CGPoint(x: cx - w * 0.2, y: cy - h * 0.4))
        path.addLine(to: CGPoint(x: cx + w * 0.4, y: cy - h * 0.1))
        path.addLine(to: CGPoint(x: cx + w * 0.5, y: cy + h * 0.5))
        path.closeSubpath()
        return path
    }
}

struct AnyShape: Shape {
    private let pathClosure: (CGRect) -> Path
    
    init<S: Shape>(_ shape: S) {
        pathClosure = { rect in shape.path(in: rect) }
    }
    
    func path(in rect: CGRect) -> Path {
        pathClosure(rect)
    }
}

// Color Hex Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
