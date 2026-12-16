//
//  DogVectorArtView.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public enum DogPuppetState: Equatable {
    case normal
    case spoiledNuzzle              // 點擊頭部：撒嬌（歪頭、抖耳、冒愛心）
    case cuteAction(CuteActionType) // 點擊身體：隨機可愛動作（小彈跳、扭扭、伸懶腰）
    case happyJump                  // 成功喝水：開心跳躍（垂直跳起 + 水花星光）
    case celebrateGoal              // 完成每日目標：慶祝動畫
    case idleRest                   // 閒置：打哈欠、休息（瞇眼、zZZ 氣泡）
    case reminderPrompt             // 適當時機：提醒喝水（豎耳、探頭）
}

public enum CuteActionType: String, CaseIterable, Equatable {
    case bounce
    case playfulWiggle
    case gentleStretch
}

extension DogPuppetState {
    public var toInteractionState: DogInteractionState {
        switch self {
        case .normal: return .idle
        case .spoiledNuzzle: return .petting(.head)
        case .cuteAction(let type): return .petting(.body(type))
        case .happyJump: return .drinking
        case .celebrateGoal: return .celebration
        case .idleRest: return .sleeping
        case .reminderPrompt: return .greeting
        }
    }
}

public struct DogVectorArtView: View {
    public let dog: Dog
    public let mood: DogMood
    public var size: CGFloat = 160
    public var isAnimated: Bool = true
    public var puppetState: DogPuppetState = .normal
    public var interactionState: DogInteractionState? = nil
    
    @State private var tailAngle: Double = 0.0
    @State private var breatheOffset: CGFloat = 0.0
    @State private var blink: Bool = false
    @State private var isSmileEyes: Bool = false
    
    // Interactive Puppet Offsets & Animations
    @State private var headTiltAngle: Double = 0.0
    @State private var earWiggleOffset: Double = 0.0
    @State private var jumpOffsetY: CGFloat = 0.0
    @State private var squashStretchX: CGFloat = 1.0
    @State private var squashStretchY: CGFloat = 1.0
    @State private var bodyWiggleAngle: Double = 0.0
    @State private var isWaggingFast: Bool = false
    @State private var showFloatingHeart: Bool = false
    @State private var heartOffsetY: CGFloat = 0.0
    @State private var heartOpacity: Double = 0.0
    @State private var showWaterBurst: Bool = false
    @State private var idleZOffset: CGFloat = 0.0
    @State private var idleZOpacity: Double = 0.0
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    public init(
        dog: Dog,
        mood: DogMood = .cheerful,
        size: CGFloat = 160,
        isAnimated: Bool = true,
        puppetState: DogPuppetState = .normal,
        interactionState: DogInteractionState? = nil
    ) {
        self.dog = dog
        self.mood = mood
        self.size = size
        self.isAnimated = isAnimated
        self.puppetState = puppetState
        self.interactionState = interactionState
    }
    
    private var activeInteractionState: DogInteractionState {
        if let state = interactionState {
            return state
        }
        return puppetState.toInteractionState
    }
    
    public var body: some View {
        ZStack {
            // Glow effect for fully hydrated mood or goal celebration
            if mood == .fullyHydrated || activeInteractionState == .celebration {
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
                .rotationEffect(.degrees(tailAngle * (isWaggingFast ? 1.5 : 1.0)), anchor: .bottomLeading)
            
            // Dog Body
            dogBodyView
                .offset(y: breatheOffset)
                .rotationEffect(.degrees(bodyWiggleAngle))
                .scaleEffect(x: squashStretchX, y: squashStretchY)
            
            // Dog Head & Face
            dogHeadView
                .offset(y: breatheOffset * 0.6)
                .rotationEffect(.degrees(headTiltAngle), anchor: .bottom)
            
            // Mood Sparkles & Accessories
            moodOverlays
            
            // Interactive Puppet Overlays (Floating heart, Zzz bubbles, Water droplet)
            puppetOverlays
        }
        .offset(y: jumpOffsetY)
        .frame(width: size, height: size)
        .onAppear {
            setupAnimations()
            if activeInteractionState != .idle {
                applyInteractionState(activeInteractionState)
            }
        }
        .onChange(of: mood) { _, _ in
            setupAnimations()
        }
        .onChange(of: puppetState) { _, newState in
            if interactionState == nil {
                applyInteractionState(newState.toInteractionState)
            }
        }
        .onChange(of: interactionState) { _, newState in
            if let state = newState {
                applyInteractionState(state)
            }
        }
        .task(id: isAnimated) {
            guard isAnimated && !reduceMotion else { return }
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 3_800_000_000)
                if Task.isCancelled { break }
                withAnimation(.easeInOut(duration: 0.12)) {
                    blink = true
                }
                try? await Task.sleep(nanoseconds: 140_000_000)
                if Task.isCancelled { break }
                withAnimation(.easeInOut(duration: 0.12)) {
                    blink = false
                }
            }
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
            
            // Underbelly / Chest patch
            if dog.coatColor == .yellowWhite || dog.coatColor == .spotted || dog.coatColor == .blackBack {
                Ellipse()
                    .fill(dog.coatColor.secondaryColor)
                    .frame(width: size * 0.32, height: size * 0.30)
                    .offset(y: size * 0.20)
            }
            
            // Front paws
            HStack(spacing: size * 0.14) {
                RoundedRectangle(cornerRadius: size * 0.04)
                    .fill(dog.coatColor == .yellowWhite ? dog.coatColor.secondaryColor : dog.coatColor.primaryColor)
                    .frame(width: size * 0.11, height: size * 0.16)
                
                RoundedRectangle(cornerRadius: size * 0.04)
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
            EarShape(earType: dog.earType, scale: 1.0)
                .fill(dog.coatColor.primaryColor)
                .overlay(
                    EarShape(earType: dog.earType, scale: 0.6)
                        .fill(Color.pink.opacity(0.25))
                )
                .frame(width: size * 0.14, height: size * 0.20)
                .rotationEffect(earAngle(isLeft: true))
            
            // Right Ear
            EarShape(earType: dog.earType, scale: 1.0)
                .fill(dog.coatColor.primaryColor)
                .overlay(
                    EarShape(earType: dog.earType, scale: 0.6)
                        .fill(Color.pink.opacity(0.25))
                )
                .frame(width: size * 0.14, height: size * 0.20)
                .rotationEffect(earAngle(isLeft: false))
        }
        .offset(y: -size * 0.20 + earWiggleOffset)
    }
    
    private func earAngle(isLeft: Bool) -> Angle {
        if activeInteractionState == .sleeping {
            return .degrees(isLeft ? -30 : 30) // Droopy resting ears
        }
        if activeInteractionState == .greeting {
            return .degrees(isLeft ? -2 : 2)   // Perked up alert ears
        }
        if case .petting(let type) = activeInteractionState {
            switch type {
            case .ears:
                return .degrees(isLeft ? -36 + earWiggleOffset : 36 - earWiggleOffset)
            case .bellyRoll:
                return .degrees(isLeft ? -22 : 22)
            default:
                break
            }
        }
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
        } else if isSmileEyes {
            // Smiling happy eyes (^ ^)
            Path { path in
                path.move(to: CGPoint(x: 0, y: size * 0.016))
                path.addQuadCurve(
                    to: CGPoint(x: size * 0.07, y: size * 0.016),
                    control: CGPoint(x: size * 0.035, y: -size * 0.008)
                )
            }
            .stroke(Color.black.opacity(0.85), lineWidth: 2.2)
            .frame(width: size * 0.07, height: size * 0.02)
        } else if activeInteractionState == .sleeping {
            // Peaceful sleepy / resting eyes
            Capsule()
                .fill(Color.black.opacity(0.75))
                .frame(width: size * 0.07, height: size * 0.016)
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
    
    // MARK: - Puppet Overlays (Phase 2 Interactive Animations)
    
    @ViewBuilder
    private var puppetOverlays: some View {
        // Floating Heart on spoiled nuzzle
        if showFloatingHeart {
            Image(systemName: "heart.fill")
                .font(.system(size: size * 0.15))
                .foregroundStyle(Color.pink)
                .offset(x: size * 0.20, y: -size * 0.28 + heartOffsetY)
                .opacity(heartOpacity)
        }
        
        // Water droplet & sparkle burst on successful drinking
        if showWaterBurst {
            HStack(spacing: size * 0.32) {
                Image(systemName: "drop.fill")
                    .font(.system(size: size * 0.13))
                    .foregroundStyle(AppTheme.waterBlue)
                Image(systemName: "sparkle")
                    .font(.system(size: size * 0.13, weight: .bold))
                    .foregroundStyle(AppTheme.riceGold)
            }
            .offset(y: -size * 0.28)
            .transition(.scale.combined(with: .opacity))
        }
        
        // Yawning / Sleepy Zzz on idle rest or sleeping
        if activeInteractionState == .sleeping {
            HStack(alignment: .bottom, spacing: 2) {
                Text("z")
                    .font(.system(size: size * 0.08, weight: .bold, design: .rounded))
                Text("Z")
                    .font(.system(size: size * 0.11, weight: .bold, design: .rounded))
                Text("Z")
                    .font(.system(size: size * 0.14, weight: .black, design: .rounded))
            }
            .foregroundStyle(AppTheme.waterBlue.opacity(0.85))
            .offset(x: size * 0.26, y: -size * 0.28 + idleZOffset)
            .opacity(idleZOpacity)
        }
        
        // Reminder prompt / Greeting alert indicator
        if activeInteractionState == .greeting {
            Image(systemName: "drop.circle.fill")
                .font(.system(size: size * 0.18))
                .foregroundStyle(AppTheme.waterBlue)
                .offset(x: size * 0.24, y: -size * 0.32)
                .shadow(color: AppTheme.waterBlue.opacity(0.4), radius: 4)
                .transition(.scale.combined(with: .opacity))
        }
    }
    
    // MARK: - State Animations Handling
    
    public func applyPuppetState(_ state: DogPuppetState) {
        applyInteractionState(state.toInteractionState)
    }
    
    public func applyInteractionState(_ state: DogInteractionState) {
        guard !reduceMotion else { return }
        
        switch state {
        case .idle:
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                headTiltAngle = 0.0
                earWiggleOffset = 0.0
                jumpOffsetY = 0.0
                squashStretchX = 1.0
                squashStretchY = 1.0
                bodyWiggleAngle = 0.0
                showFloatingHeart = false
                showWaterBurst = false
                isWaggingFast = false
                idleZOpacity = 0.0
                isSmileEyes = false
            }
            
        case .greeting:
            withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                headTiltAngle = 6.0
                earWiggleOffset = 3.0
                jumpOffsetY = -8.0
                isWaggingFast = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
                    jumpOffsetY = 0.0
                }
            }
            
        case .petting(let type):
            switch type {
            case .head:
                withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
                    headTiltAngle = 10.0
                    earWiggleOffset = 4.0
                    showFloatingHeart = true
                    heartOffsetY = -22.0
                    heartOpacity = 1.0
                    isWaggingFast = true
                    blink = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    withAnimation { blink = false }
                }
                
            case .ears:
                withAnimation(.easeInOut(duration: 0.12).repeatCount(6, autoreverses: true)) {
                    earWiggleOffset = 6.0
                    isSmileEyes = true
                    isWaggingFast = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) {
                    withAnimation(.spring()) {
                        earWiggleOffset = 0.0
                    }
                }
                
            case .body(let action):
                applyCuteAction(action)
                
            case .belly:
                withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                    headTiltAngle = -6.0
                    jumpOffsetY = -4.0
                    squashStretchX = 1.06
                    squashStretchY = 0.94
                    isSmileEyes = true
                    isWaggingFast = true
                }
                
            case .bellyRoll:
                withAnimation(.spring(response: 0.45, dampingFraction: 0.6)) {
                    bodyWiggleAngle = 45.0
                    headTiltAngle = -12.0
                    squashStretchX = 1.12
                    squashStretchY = 0.88
                    jumpOffsetY = 4.0
                    isSmileEyes = true
                    isWaggingFast = true
                    showFloatingHeart = true
                    heartOffsetY = -26.0
                    heartOpacity = 1.0
                }
                
            case .continuous:
                withAnimation(.easeInOut(duration: 0.2).repeatCount(8, autoreverses: true)) {
                    headTiltAngle = 5.0
                }
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    isSmileEyes = true
                    isWaggingFast = true
                    showFloatingHeart = true
                    heartOffsetY = -30.0
                    heartOpacity = 1.0
                }
                
            case .nuzzle:
                withAnimation(.easeInOut(duration: 0.22).repeatCount(4, autoreverses: true)) {
                    headTiltAngle = 8.0
                    isWaggingFast = true
                    isSmileEyes = true
                }
            }
            
        case .playing(let action):
            applyCuteAction(CuteActionType(rawValue: action.rawValue) ?? .bounce)
            
        case .speaking:
            withAnimation(.easeInOut(duration: 0.15).repeatCount(6, autoreverses: true)) {
                headTiltAngle = 4.0
                isWaggingFast = true
            }
            
        case .happy:
            withAnimation(.spring(response: 0.3, dampingFraction: 0.55)) {
                jumpOffsetY = -14.0
                isWaggingFast = true
                isSmileEyes = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.spring()) {
                    jumpOffsetY = 0.0
                }
            }
            
        case .sleeping:
            withAnimation(.easeInOut(duration: 0.8)) {
                headTiltAngle = -5.0
                earWiggleOffset = -2.0
                idleZOffset = -18.0
                idleZOpacity = 1.0
                isWaggingFast = false
                isSmileEyes = false
            }
            
        case .drinking:
            withAnimation(.spring(response: 0.35, dampingFraction: 0.55)) {
                jumpOffsetY = -26.0
                squashStretchX = 0.92
                squashStretchY = 1.10
                showWaterBurst = true
                isWaggingFast = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
                    jumpOffsetY = 0.0
                    squashStretchX = 1.10
                    squashStretchY = 0.90
                }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                withAnimation(.spring()) {
                    squashStretchX = 1.0
                    squashStretchY = 1.0
                    showWaterBurst = false
                    isWaggingFast = false
                }
            }
            
        case .celebration:
            withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) {
                jumpOffsetY = -34.0
                squashStretchX = 0.88
                squashStretchY = 1.14
                isWaggingFast = true
                showWaterBurst = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
                    jumpOffsetY = 0.0
                    squashStretchX = 1.08
                    squashStretchY = 0.92
                }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                withAnimation(.spring()) {
                    squashStretchX = 1.0
                    squashStretchY = 1.0
                    isWaggingFast = false
                    showWaterBurst = false
                }
            }
        }
    }
    
    private func applyCuteAction(_ type: CuteActionType) {
        switch type {
        case .bounce:
            withAnimation(.spring(response: 0.25, dampingFraction: 0.5)) {
                jumpOffsetY = -16.0
                squashStretchX = 0.94
                squashStretchY = 1.08
                isWaggingFast = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    jumpOffsetY = 0.0
                    squashStretchX = 1.06
                    squashStretchY = 0.94
                }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
                withAnimation(.spring()) {
                    squashStretchX = 1.0
                    squashStretchY = 1.0
                    isWaggingFast = false
                }
            }
            
        case .playfulWiggle:
            withAnimation(.easeInOut(duration: 0.14).repeatCount(4, autoreverses: true)) {
                bodyWiggleAngle = 7.5
                isWaggingFast = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                withAnimation(.spring()) {
                    bodyWiggleAngle = 0.0
                    isWaggingFast = false
                }
            }
            
        case .gentleStretch:
            withAnimation(.easeInOut(duration: 0.4)) {
                squashStretchX = 1.10
                squashStretchY = 0.92
                headTiltAngle = -6.0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    squashStretchX = 1.0
                    squashStretchY = 1.0
                    headTiltAngle = 0.0
                }
            }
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
        
        // Note: Blinking is handled safely via .task(id: isAnimated) on the view,
        // which automatically invalidates on view disappearance, preventing memory and timer leaks.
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

struct EarShape: Shape {
    let earType: DogEarType
    var scale: CGFloat = 1.0
    
    func path(in rect: CGRect) -> Path {
        switch earType {
        case .prick:
            return PrickEarShape(scale: scale).path(in: rect)
        case .floppy:
            return FloppyEarShape(scale: scale).path(in: rect)
        case .semiPrick, .round:
            return SemiPrickEarShape(scale: scale).path(in: rect)
        }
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
