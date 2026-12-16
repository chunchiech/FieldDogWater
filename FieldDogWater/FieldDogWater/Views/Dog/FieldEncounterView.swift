//
//  FieldEncounterView.swift
//  FieldDogWater
//
//  Created by Antigravity on 2026/9/28.
//

import SwiftUI

public struct FieldEncounterView: View {
    public let dog: Dog
    @ObservedObject var viewModel: HydrationViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var step: Int = 0
    @State private var dogScale: CGFloat = 0.5
    @State private var dogOpacity: Double = 0.0
    @State private var showAdoptButton: Bool = false
    @State private var showConfetti: Bool = false
    
    public init(dog: Dog, viewModel: HydrationViewModel) {
        self.dog = dog
        self.viewModel = viewModel
    }
    
    public var body: some View {
        ZStack {
            // Warm Countryside Background
            LinearGradient(
                colors: [
                    AppTheme.riceGold.opacity(0.25),
                    AppTheme.freshSprout.opacity(0.18),
                    AppTheme.background
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Spacer()
                
                // Step 1: Rustling Field Teaser
                Text(LocaleHelper.isEnglish ? "🌾 Something is rustling in the field..." : "🌾 田野裡好像有什麼……")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.paddyGreen)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 8)
                    .background(
                        Capsule()
                            .fill(AppTheme.cardSurface)
                            .shadow(color: Color.black.opacity(0.04), radius: 6, y: 2)
                    )
                    .opacity(step >= 1 ? 1.0 : 0.0)
                    .animation(.easeInOut(duration: 0.6), value: step)
                
                // Step 2: Glowing Dog Stage
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [AppTheme.riceGold.opacity(0.4), Color.clear],
                                center: .center,
                                startRadius: 30,
                                endRadius: 130
                            )
                        )
                        .frame(width: 260, height: 260)
                    
                    DogVisualView(
                        dog: dog,
                        mood: .excited,
                        size: 160
                    )
                    .scaleEffect(dogScale)
                    .opacity(dogOpacity)
                }
                .padding(.vertical, 6)
                
                // Step 3 & 4: Meeting Announcement & Dog Profile
                VStack(spacing: 10) {
                    Text(LocaleHelper.isEnglish ? "You met a new countryside companion!" : "你遇見了一位新的田園夥伴！")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(AppTheme.paddyGreen)
                    
                    HStack(spacing: 8) {
                        Text(dog.displayName)
                            .font(.system(size: 28, weight: .black, design: .rounded))
                            .foregroundStyle(.primary)
                        
                        RarityTagView(rarity: dog.rarity)
                    }
                    
                    HStack(spacing: 10) {
                        Text(dog.displayBreed)
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(AppTheme.cardSurface))
                            .foregroundStyle(AppTheme.paddyGreen)
                        
                        Text(dog.coatColor.title)
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(AppTheme.cardSurface))
                            .foregroundStyle(.secondary)
                        
                        Text(dog.earType.title)
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(AppTheme.cardSurface))
                            .foregroundStyle(.secondary)
                    }
                    
                    if !dog.displayFeatures.isEmpty {
                        Text("\(LocaleHelper.isEnglish ? "Features: " : "特徵：")\(dog.displayFeatures)")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(AppTheme.earthBrown)
                            .padding(.top, 2)
                    }
                    
                    Text(dog.displayDescription)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                        .padding(.horizontal, 28)
                        .padding(.top, 4)
                }
                .opacity(step >= 2 ? 1.0 : 0.0)
                .animation(.easeInOut(duration: 0.7), value: step)
                
                // Step 5: Decision Narrative
                Text(LocaleHelper.isEnglish ? "🐾 It decided to follow you home!" : "牠決定跟你回家了！")
                    .font(.headline.weight(.heavy))
                    .foregroundStyle(AppTheme.paddyGreen)
                    .opacity(step >= 3 ? 1.0 : 0.0)
                    .animation(.easeInOut(duration: 0.6), value: step)
                
                Spacer()
                
                // Adoption Action Button
                if showAdoptButton {
                    Button {
                        viewModel.adoptDog(dog.id)
                        dismiss()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "heart.fill")
                                .foregroundStyle(.pink)
                            Text(LocaleHelper.isEnglish ? "Adopt Companion" : "收留牠")
                                .font(.headline.weight(.bold))
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(AppTheme.paddyGradient)
                                .shadow(color: AppTheme.paddyGreen.opacity(0.35), radius: 8, y: 4)
                        )
                    }
                    .padding(.horizontal, 24)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .accessibilityIdentifier("adopt_dog_button")
                }
            }
            .padding(.bottom, 36)
            
            if showConfetti {
                ConfettiView()
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }
        }
        .onAppear {
            runEncounterSequence()
        }
    }
    
    private func runEncounterSequence() {
        // Step 1: Rustling hint
        withAnimation(.easeIn(duration: 0.4)) {
            step = 1
        }
        
        // Step 2: Dog leaps into view
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            AppHaptics.tap()
            withAnimation(.spring(response: 0.7, dampingFraction: 0.65)) {
                dogScale = 1.0
                dogOpacity = 1.0
                step = 2
            }
        }
        
        // Step 3: Decision & adopt button
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
            AppHaptics.goalReached()
            withAnimation(.spring(response: 0.6, dampingFraction: 0.75)) {
                step = 3
                showAdoptButton = true
                showConfetti = true
            }
        }
    }
}
