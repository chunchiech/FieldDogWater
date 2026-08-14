//
//  FieldView.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public struct FieldView: View {
    @ObservedObject var viewModel: HydrationViewModel
    @ObservedObject var storeManager = StoreKitManager.shared
    
    @State private var selectedThemeFilter: FieldTheme? = nil
    @State private var selectedFieldForDetail: FieldScene? = nil
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // MARK: - Active Field Banner with Live Progression
                    activeFieldHeroSection
                    
                    // MARK: - Stage Progression Indicators
                    stageMilestonesCard
                    
                    // MARK: - Theme Filter Chips
                    themeFilterSection
                    
                    // MARK: - Field Collection Grid (20+ Scenes)
                    fieldCollectionGrid
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 32)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle("田野風光")
            .sheet(item: $selectedFieldForDetail) { scene in
                FieldDetailSheet(
                    scene: scene,
                    viewModel: viewModel,
                    storeManager: storeManager
                )
            }
        }
    }
    
    // MARK: - Active Field Hero
    
    private var activeFieldHeroSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            FieldVectorSceneView(
                scene: viewModel.currentField,
                stage: viewModel.currentFieldStage,
                progress: viewModel.progress,
                height: 200
            )
            
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(viewModel.currentField.name)
                            .font(.title3.weight(.bold))
                        
                        Text("(\(viewModel.currentFieldStage.stageName))")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppTheme.paddyGreen)
                    }
                    
                    Text(viewModel.currentFieldStage.description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(viewModel.progressPercentageInt)%")
                        .font(.title3.weight(.black))
                        .foregroundStyle(AppTheme.paddyGreen)
                    
                    Text("\(Int(viewModel.todayEffectiveHydrationML)) / \(Int(viewModel.dailyGoalML)) ml")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 4)
        }
    }
    
    // MARK: - Stage Progression Milestones
    
    private var stageMilestonesCard: some View {
        CountrysideHeaderCard(
            title: "生長進度階段",
            subtitle: "喝水澆灌大地",
            icon: "sparkles"
        ) {
            VStack(spacing: 12) {
                // Progress Bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color(uiColor: .tertiarySystemFill))
                            .frame(height: 10)
                        
                        Capsule()
                            .fill(AppTheme.paddyGradient)
                            .frame(width: geo.size.width * min(1.0, max(0.0, viewModel.progress)), height: 10)
                    }
                }
                .frame(height: 10)
                
                // Stage breakdown
                HStack(alignment: .top, spacing: 4) {
                    ForEach(FieldStage.allCases, id: \.self) { stage in
                        let isCurrentOrPassed = stageIndex(stage) <= stageIndex(viewModel.currentFieldStage)
                        VStack(spacing: 4) {
                            Circle()
                                .fill(isCurrentOrPassed ? AppTheme.freshSprout : Color(uiColor: .quaternarySystemFill))
                                .frame(width: 8, height: 8)
                            
                            Text(stage.stageName)
                                .font(.system(size: 10, weight: isCurrentOrPassed ? .bold : .regular))
                                .foregroundStyle(isCurrentOrPassed ? .primary : .secondary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
        }
    }
    
    private func stageIndex(_ stage: FieldStage) -> Int {
        switch stage {
        case .wasteland: return 0
        case .tinySprouts: return 1
        case .growingPlants: return 2
        case .ricePaddy: return 3
        case .nearComplete: return 4
        case .lushParadise: return 5
        }
    }
    
    // MARK: - Theme Filter Section
    
    private var themeFilterSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Button {
                    AppHaptics.tap()
                    selectedThemeFilter = nil
                } label: {
                    Text("全部田野 (\(FieldCatalog.allFields.count))")
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(
                            Capsule()
                                .fill(selectedThemeFilter == nil ? AppTheme.paddyGreen : AppTheme.cardSurface)
                        )
                        .foregroundStyle(selectedThemeFilter == nil ? .white : .primary)
                }
                .buttonStyle(.plain)
                
                ForEach(FieldTheme.allCases, id: \.self) { theme in
                    let count = FieldCatalog.allFields.filter { $0.theme == theme }.count
                    Button {
                        AppHaptics.tap()
                        selectedThemeFilter = theme
                    } label: {
                        Text("\(theme.rawValue) (\(count))")
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(
                                Capsule()
                                    .fill(selectedThemeFilter == theme ? AppTheme.paddyGreen : AppTheme.cardSurface)
                            )
                            .foregroundStyle(selectedThemeFilter == theme ? .white : .primary)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    // MARK: - Field Collection Grid
    
    private var fieldCollectionGrid: some View {
        let filteredFields = FieldCatalog.allFields.filter {
            if let filter = selectedThemeFilter {
                return $0.theme == filter
            }
            return true
        }
        
        return LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 16) {
            ForEach(filteredFields) { scene in
                let isCurrent = viewModel.currentField.id == scene.id
                let isLocked = scene.premiumRequired && !storeManager.isPremiumUnlocked
                
                Button {
                    AppHaptics.tap()
                    selectedFieldForDetail = scene
                } label: {
                    VStack(alignment: .leading, spacing: 8) {
                        ZStack(alignment: .topTrailing) {
                            FieldVectorSceneView(
                                scene: scene,
                                stage: isCurrent ? viewModel.currentFieldStage : .ricePaddy,
                                progress: isCurrent ? viewModel.progress : 0.75,
                                height: 110
                            )
                            
                            if isLocked {
                                PremiumBadge()
                                    .padding(8)
                            } else if isCurrent {
                                HStack(spacing: 3) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.caption2)
                                    Text("使用中")
                                        .font(.caption2.weight(.bold))
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Capsule().fill(AppTheme.paddyGreen))
                                .foregroundStyle(.white)
                                .padding(8)
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(scene.name)
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(.primary)
                                .lineLimit(1)
                            
                            Text(scene.description)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                        }
                        .padding(.horizontal, 4)
                        .padding(.bottom, 6)
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(AppTheme.cardSurface)
                            .shadow(color: Color.black.opacity(0.04), radius: 6, y: 2)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(isCurrent ? AppTheme.paddyGreen : Color.clear, lineWidth: 2)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - Field Detail Sheet

public struct FieldDetailSheet: View {
    public let scene: FieldScene
    @ObservedObject var viewModel: HydrationViewModel
    @ObservedObject var storeManager: StoreKitManager
    @Environment(\.dismiss) private var dismiss
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    FieldVectorSceneView(
                        scene: scene,
                        stage: .lushParadise,
                        progress: 1.0,
                        height: 220
                    )
                    
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text(scene.name)
                                .font(.title2.weight(.black))
                            
                            Spacer()
                            
                            Text(scene.theme.rawValue)
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Capsule().fill(AppTheme.freshSprout.opacity(0.2)))
                                .foregroundStyle(AppTheme.paddyGreen)
                        }
                        
                        Text(scene.description)
                            .font(.body)
                            .foregroundStyle(.secondary)
                        
                        Divider()
                            .padding(.vertical, 8)
                        
                        Text("田野解鎖與特色")
                            .font(.headline.weight(.bold))
                        
                        HStack(spacing: 12) {
                            featurePill(icon: "sun.max.fill", text: "日出晨光變化")
                            featurePill(icon: "wind", text: "動態微風漣漪")
                            featurePill(icon: "sparkles", text: "豐收專屬特效")
                        }
                    }
                    .padding(.horizontal)
                    
                    Spacer(minLength: 30)
                    
                    let isCurrent = viewModel.currentField.id == scene.id
                    let isLocked = scene.premiumRequired && !storeManager.isPremiumUnlocked
                    
                    if isCurrent {
                        Text("✓ 目前正在守護這片田野")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(AppTheme.paddyGreen)
                    } else if isLocked {
                        Button {
                            dismiss()
                            viewModel.showPaywallSheet = true
                        } label: {
                            HStack {
                                Image(systemName: "crown.fill")
                                Text("解鎖田野風光 (PRO)")
                            }
                            .font(.headline.weight(.bold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(AppTheme.premiumGradient)
                            )
                        }
                        .padding(.horizontal)
                    } else {
                        Button {
                            AppHaptics.tap()
                            viewModel.selectField(scene.id)
                            dismiss()
                        } label: {
                            Text("切換為當前田野")
                                .font(.headline.weight(.bold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(AppTheme.paddyGradient)
                                )
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.bottom, 24)
            }
            .navigationTitle("田野詳情")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("關閉") { dismiss() }
                }
            }
        }
    }
    
    private func featurePill(icon: String, text: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.body)
                .foregroundStyle(AppTheme.paddyGreen)
            Text(text)
                .font(.caption2.weight(.medium))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(AppTheme.cardSurface)
        )
    }
}
