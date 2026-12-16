//
//  FieldView.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public struct FieldView: View {
    @ObservedObject var viewModel: HydrationViewModel
    @ObservedObject var storeManager: StoreKitManager
    
    @State private var selectedThemeFilter: FieldTheme? = nil
    @State private var selectedFieldForDetail: FieldScene? = nil
    
    public init(viewModel: HydrationViewModel, storeManager: StoreKitManager = StoreKitManager.shared) {
        self.viewModel = viewModel
        self.storeManager = storeManager
    }
    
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
                .padding(.bottom, 80)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle(LocalizedStringKey("field_nav_title"))
            .accessibilityIdentifier("Field")
            .sheet(item: $selectedFieldForDetail) { scene in
                FieldDetailSheet(
                    scene: scene,
                    viewModel: viewModel,
                    storeManager: storeManager
                )
            }
            .sheet(isPresented: $viewModel.showPaywallSheet) {
                PremiumPaywallView()
            }
        }
    }
    
    // MARK: - Active Field Hero
    
    private var activeFieldHeroSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack(alignment: .bottomTrailing) {
                FieldVectorSceneView(
                    scene: viewModel.currentField,
                    stage: viewModel.currentFieldStage,
                    progress: viewModel.progress,
                    height: 200
                )
                
                // Active Companion Mascot Badge
                HStack(spacing: 6) {
                    DogVisualView(
                        dog: viewModel.currentDog,
                        mood: viewModel.currentDogMood,
                        size: 34,
                        isAnimated: false
                    )
                    .clipShape(Circle())
                    
                    Text(viewModel.currentDog.displayName)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.primary)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    Capsule()
                        .fill(AppTheme.cardSurface)
                        .shadow(color: Color.black.opacity(0.1), radius: 4, y: 2)
                )
                .padding(10)
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(viewModel.currentField.displayName)
                            .font(.title3.weight(.bold))
                            .accessibilityIdentifier("field_active_hero_name")
                        
                        Text("(\(viewModel.currentFieldStage.stageName))")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppTheme.paddyGreen)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    
                    Text(viewModel.currentFieldStage.description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .layoutPriority(1)
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(viewModel.progressPercentageInt)%")
                        .font(.title3.weight(.black))
                        .foregroundStyle(AppTheme.paddyGreen)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    
                    Text("\(viewModel.formatVolume(ml: viewModel.todayEffectiveHydrationML)) / \(viewModel.formatVolume(ml: viewModel.dailyGoalML))")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                .frame(minWidth: 160)
                .layoutPriority(2)
            }
            .padding(.horizontal, 4)
        }
    }
    
    // MARK: - Stage Progression Milestones
    
    private var stageMilestonesCard: some View {
        CountrysideHeaderCard(
            title: String(localized: "field_growth_milestones"),
            subtitle: String(localized: "app_tagline"),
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
                                .minimumScaleFactor(0.7)
                                .layoutPriority(1)
                        }
                        .frame(minWidth: 50, maxWidth: .infinity)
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
                    Text("\(String(localized: "dog_filter_all")) (\(FieldCatalog.allFields.count))")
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
                        Text("\(theme.title) (\(count))")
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
                let isProUser = storeManager.isPremiumUnlocked || viewModel.hasPremiumAccess
                let isProLocked = scene.premiumRequired && !isProUser
                let isFreeLocked = !scene.premiumRequired && !scene.unlockedByDefault
                let isUnlocked = !isProLocked && !isFreeLocked
                
                Button {
                    if isUnlocked {
                        AppHaptics.tap()
                        viewModel.selectField(scene.id)
                    } else if isProLocked {
                        AppHaptics.warning()
                        viewModel.showPaywallSheet = true
                    } else {
                        AppHaptics.warning()
                    }
                } label: {
                    VStack(alignment: .leading, spacing: 8) {
                        ZStack(alignment: .topTrailing) {
                            FieldVectorSceneView(
                                scene: scene,
                                stage: isCurrent ? viewModel.currentFieldStage : .ricePaddy,
                                progress: isCurrent ? viewModel.progress : 0.75,
                                height: 110
                            )
                            
                            if isProLocked {
                                PremiumBadge()
                                    .padding(8)
                            } else if isFreeLocked {
                                HStack(spacing: 3) {
                                    Image(systemName: "lock.fill")
                                        .font(.caption2)
                                    Text(LocalizedStringKey("Locked"))
                                        .font(.caption2.weight(.bold))
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Capsule().fill(Color.black.opacity(0.6)))
                                .foregroundStyle(.white)
                                .padding(8)
                            } else if isCurrent {
                                HStack(spacing: 3) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.caption2)
                                    Text(LocalizedStringKey("field_selected_status"))
                                        .font(.caption2.weight(.bold))
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Capsule().fill(AppTheme.paddyGreen))
                                .foregroundStyle(.white)
                                .padding(8)
                                .accessibilityIdentifier("field_status_active_\(scene.id)")
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(scene.displayName)
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(.primary)
                                .lineLimit(1)
                            
                            Text(scene.displayDescription)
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
                .accessibilityIdentifier("field_card_\(scene.id)")
                .contextMenu {
                    Button {
                        selectedFieldForDetail = scene
                    } label: {
                        Label(LocaleHelper.isEnglish ? "View Field Details" : "查看田野詳情", systemImage: "info.circle")
                    }
                    if isUnlocked && !isCurrent {
                        Button {
                            AppHaptics.tap()
                            viewModel.selectField(scene.id)
                        } label: {
                            Label(LocaleHelper.isEnglish ? "Equip Field" : "套用田野", systemImage: "checkmark.circle")
                        }
                    }
                }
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
    
    public init(
        scene: FieldScene,
        viewModel: HydrationViewModel,
        storeManager: StoreKitManager = StoreKitManager.shared
    ) {
        self.scene = scene
        self.viewModel = viewModel
        self.storeManager = storeManager
    }
    
    private var isProUser: Bool {
        storeManager.isPremiumUnlocked || viewModel.hasPremiumAccess
    }
    
    private var isLocked: Bool {
        scene.premiumRequired && !isProUser
    }
    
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
                            Text(scene.displayName)
                                .font(.title2.weight(.black))
                            
                            Spacer()
                            
                            Text(scene.theme.title)
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Capsule().fill(AppTheme.freshSprout.opacity(0.2)))
                                .foregroundStyle(AppTheme.paddyGreen)
                        }
                        
                        Text(scene.displayDescription)
                            .font(.body)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal)
                    
                    Spacer(minLength: 30)
                    
                    let isCurrent = viewModel.currentField.id == scene.id
                    
                    if isCurrent {
                        HStack(spacing: 6) {
                            Image(systemName: "checkmark.circle.fill")
                            Text(LocalizedStringKey("field_selected_status"))
                        }
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(AppTheme.paddyGreen)
                        .padding(.vertical, 12)
                    } else if isLocked {
                        Button {
                            dismiss()
                            viewModel.showPaywallSheet = true
                        } label: {
                            HStack {
                                Image(systemName: "crown.fill")
                                Text(LocalizedStringKey("paywall_subscribe_button"))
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
                            Text(LocalizedStringKey("field_select_button"))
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
            .navigationTitle(scene.displayName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(LocalizedStringKey("btn_close")) { dismiss() }
                }
            }
        }
    }
}
