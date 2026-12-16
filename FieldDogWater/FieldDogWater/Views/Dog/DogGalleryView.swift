//
//  DogGalleryView.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public enum DogGalleryFilter: Hashable, Identifiable {
    case all
    case rarity(DogRarity)
    
    public var id: String {
        switch self {
        case .all: return "all"
        case .rarity(let r): return "rarity_\(r.rawValue)"
        }
    }
    
    public var title: String {
        switch self {
        case .all:
            return LocaleHelper.isEnglish ? "All" : "全部"
        case .rarity(let r):
            return r.title
        }
    }
}

public struct DogGalleryView: View {
    @ObservedObject var viewModel: HydrationViewModel
    @ObservedObject var storeManager = StoreKitManager.shared
    
    @State private var selectedFilter: DogGalleryFilter = .all
    @State private var selectedDogForDetail: Dog? = nil
    @State private var searchText: String = ""
    
    public init(viewModel: HydrationViewModel, storeManager: StoreKitManager = StoreKitManager.shared) {
        self.viewModel = viewModel
        self.storeManager = storeManager
    }
    
    private var isPro: Bool {
        storeManager.hasPremiumAccess || viewModel.hasPremiumAccess
    }
    
    public var body: some View {
        #if DEBUG
        let _ = {
            print("[PRO UI DEBUG] DogGalleryView isPremiumUnlocked = \(storeManager.isPremiumUnlocked), hasLifetimePro = \(storeManager.hasLifetimePro), instance = \(Unmanaged.passUnretained(storeManager).toOpaque())")
        }()
        #endif
        return NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // MARK: - Current Companion Hero Card
                    currentCompanionCard
                    
                    // MARK: - Filter Bar
                    galleryFilterBar
                    
                    // MARK: - 🐕 2D 田園犬圖鑑 (105 隻)
                    if !filteredPastoralDogs.isEmpty {
                        pastoralDogsSection
                    }
                    
                    // MARK: - ✨ 3D 特別展示 (柯基小福)
                    if !filteredSpecialDogs.isEmpty {
                        specialShowcaseSection
                    }
                    
                    if filteredPastoralDogs.isEmpty && filteredSpecialDogs.isEmpty {
                        emptyFilterState
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 32)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle(LocalizedStringKey("dog_gallery_nav_title"))
            .accessibilityIdentifier("Dog")
            .searchable(text: $searchText, prompt: "Search...")
            .sheet(item: $selectedDogForDetail) { dog in
                DogDetailSheet(
                    dog: dog,
                    viewModel: viewModel,
                    storeManager: storeManager
                )
            }
            .onAppear {
                viewModel.checkAchievements()
                viewModel.syncDogUnlockState()
                let ruralCount = isPro ? DogCatalog.ruralDogs.count : DogCatalog.ruralDogs.filter { viewModel.isDogUnlocked($0) }.count
                print("[ANNUAL DEBUG] DogGalleryView onAppear: isPro=\(isPro), unlockedRuralCount=\(ruralCount), totalRuralCount=\(DogCatalog.ruralDogs.count)")
            }
            .onChange(of: storeManager.isPremiumUnlocked) { _, newValue in
                print("[ANNUAL DEBUG] DogGalleryView onChange isPremiumUnlocked: \(newValue)")
                viewModel.syncDogUnlockState()
            }
            .onReceive(storeManager.$isPremiumUnlocked) { newValue in
                print("[ANNUAL DEBUG] DogGalleryView onReceive isPremiumUnlocked: \(newValue)")
                viewModel.syncDogUnlockState()
            }
            .onReceive(NotificationCenter.default.publisher(for: .premiumEntitlementDidChange)) { _ in
                print("[ANNUAL DEBUG] DogGalleryView onReceive premiumEntitlementDidChange")
                viewModel.syncDogUnlockState()
            }
        }
    }
    
    // MARK: - Current Companion Card
    
    private var currentCompanionCard: some View {
        CountrysideHeaderCard(
            title: String(localized: "dog_current_partner"),
            subtitle: "\(viewModel.currentDog.rarity.title)",
            icon: "pawprint.fill"
        ) {
            HStack(spacing: 16) {
                DogVisualView(
                    dog: viewModel.currentDog,
                    mood: viewModel.currentDogMood,
                    size: 86
                )
                
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Text(viewModel.currentDog.displayName)
                            .font(.headline.weight(.black))
                            .accessibilityIdentifier("gallery_current_companion_name")
                        
                        RarityTagView(rarity: viewModel.currentDog.rarity)
                    }
                    
                    Text(viewModel.currentDog.displayDescription)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                    
                    HStack(spacing: 4) {
                        Image(systemName: "heart.fill")
                            .font(.caption2)
                            .foregroundStyle(.pink)
                        
                        Text(viewModel.currentDogMood.dialogue)
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(AppTheme.paddyGreen)
                            .lineLimit(1)
                    }
                }
            }
        }
    }
    
    // MARK: - Gallery Filter Bar
    
    private var galleryFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                // All Dogs Filter
                filterButton(
                    filter: .all,
                    title: "\(LocaleHelper.isEnglish ? "All" : "全部") (\(DogCatalog.allDogs.count))",
                    icon: "pawprint.fill",
                    color: AppTheme.paddyGreen,
                    identifier: "gallery_filter_all"
                )
                
                // Rarity Filters (Common, Rare, Epic, Legendary)
                ForEach(DogRarity.allCases, id: \.self) { rarity in
                    let count = DogCatalog.allDogs.filter { $0.rarity == rarity }.count
                    filterButton(
                        filter: .rarity(rarity),
                        title: "\(rarity.title) (\(count))",
                        icon: rarity.icon,
                        color: rarity.badgeColor,
                        identifier: "gallery_filter_\(rarity.rawValue)"
                    )
                }
            }
            .padding(.vertical, 2)
        }
    }
    
    private func filterButton(
        filter: DogGalleryFilter,
        title: String,
        icon: String,
        color: Color,
        identifier: String
    ) -> some View {
        let isSelected = selectedFilter == filter
        return Button {
            AppHaptics.tap()
            selectedFilter = filter
        } label: {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 8, weight: .bold))
                Text(title)
                    .font(.caption.weight(.bold))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(
                Capsule()
                    .fill(isSelected ? color : AppTheme.cardSurface)
            )
            .foregroundStyle(isSelected ? .white : .primary)
            .shadow(color: isSelected ? color.opacity(0.3) : Color.clear, radius: 4, y: 1)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(identifier)
    }
    
    // MARK: - Filtered Dog Collections
    
    private var filteredPastoralDogs: [Dog] {
        filterDogs(DogCatalog.ruralDogs)
    }
    
    private var filteredSpecialDogs: [Dog] {
        filterDogs(DogCatalog.specialCollectionDogs)
    }
    
    private func filterDogs(_ dogs: [Dog]) -> [Dog] {
        dogs.filter { dog in
            let matchesFilter: Bool
            switch selectedFilter {
            case .all:
                matchesFilter = true
            case .rarity(let r):
                matchesFilter = dog.rarity == r
            }
            
            let matchesSearch = searchText.isEmpty ||
                dog.name.localizedCaseInsensitiveContains(searchText) ||
                dog.englishName.localizedCaseInsensitiveContains(searchText) ||
                dog.displayBreed.localizedCaseInsensitiveContains(searchText)
            
            return matchesFilter && matchesSearch
        }
    }
    
    // MARK: - 🐕 Pastoral Dogs Section (2D 田園犬圖鑑)
    
    private var pastoralDogsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Section Header
            HStack(alignment: .center) {
                HStack(spacing: 6) {
                    Text(LocaleHelper.isEnglish ? "🐕 Pastoral Dog Index" : "🐕 田園犬圖鑑")
                        .font(.headline.weight(.heavy))
                        .foregroundStyle(.primary)
                    
                    let unlockedCount = isPro ? DogCatalog.ruralDogs.count : DogCatalog.ruralDogs.filter { viewModel.isDogUnlocked($0) }.count
                    Text("\(unlockedCount)/\(DogCatalog.ruralDogs.count)")
                        .font(.caption2.weight(.bold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(AppTheme.paddyGreen.opacity(0.12)))
                        .foregroundStyle(AppTheme.paddyGreen)
                        .accessibilityIdentifier("gallery_rural_dogs_count")
                }
                
                Spacer()
                
                Text(LocaleHelper.isEnglish ? "2D Handcrafted" : "2D 手繪")
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 2)
            
            // 2-Column Lazy Grid for 2D Pastoral Dogs
            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 14),
                    GridItem(.flexible(), spacing: 14)
                ],
                spacing: 16
            ) {
                ForEach(filteredPastoralDogs) { dog in
                    let isCurrent = viewModel.currentDog.id == dog.id
                    let status = isPro ? .active : viewModel.dogStatus(for: dog.id)
                    let isLocked = !isPro && !isCurrent && status == .locked
                    let isAway = !isPro && !isCurrent && status == .away
                    
                    Button {
                        AppHaptics.tap()
                        selectedDogForDetail = dog
                    } label: {
                        if isLocked {
                            lockedDogCard(for: dog)
                        } else {
                            unlockedDogCard(for: dog, isCurrent: isCurrent, isAway: isAway)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("diorama_card_\(dog.id)")
                }
            }
        }
    }
    
    // MARK: - ✨ Special Showcase Section (3D 特別展示)
    
    private var specialShowcaseSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Section Header
            HStack(alignment: .center) {
                HStack(spacing: 6) {
                    Text(LocaleHelper.isEnglish ? "✨ Special Showcase" : "✨ 特別展示")
                        .font(.headline.weight(.heavy))
                        .foregroundStyle(.primary)
                    
                    Text(LocaleHelper.isEnglish ? "3D Miniature" : "3D 微縮收藏")
                        .font(.caption2.weight(.bold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(AppTheme.riceGold.opacity(0.2)))
                        .foregroundStyle(AppTheme.earthBrown)
                }
                
                Spacer()
                
                Text(LocaleHelper.isEnglish ? "Exclusive Collection" : "特殊典藏")
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 2)
            
            // 1-Column Lazy Grid for 3D Special Showcase
            LazyVGrid(
                columns: [
                    GridItem(.flexible())
                ],
                spacing: 16
            ) {
                ForEach(filteredSpecialDogs) { dog in
                    let isCurrent = viewModel.currentDog.id == dog.id
                    
                    Button {
                        AppHaptics.tap()
                        selectedDogForDetail = dog
                    } label: {
                        specialShowcaseCard(for: dog, isCurrent: isCurrent)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("diorama_card_\(dog.id)")
                }
            }
        }
    }
    
    private func specialShowcaseCard(for dog: Dog, isCurrent: Bool) -> some View {
        HStack(spacing: 14) {
            // 3D Miniature Showcase Stage
            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(
                        RadialGradient(
                            colors: [
                                AppTheme.riceGold.opacity(0.3),
                                AppTheme.cardSurface
                            ],
                            center: .center,
                            startRadius: 10,
                            endRadius: 45
                        )
                    )
                    .frame(width: 96, height: 96)
                    .overlay(
                        Image("CorgiMiniatureDollhouse")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 88, height: 88)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .shadow(color: Color.black.opacity(0.15), radius: 4, y: 2)
                    )
                
                if isCurrent {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(AppTheme.paddyGreen)
                        .background(Circle().fill(Color.white))
                        .offset(x: 4, y: -4)
                }
            }
            
            // Info Column
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Text(dog.displayName)
                        .font(.headline.weight(.black))
                        .foregroundStyle(.primary)
                    
                    RarityTagView(rarity: dog.rarity)
                }
                
                Text(dog.displayBreed)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                HStack(spacing: 6) {
                    Text(LocaleHelper.isEnglish ? "✨ 3D Showcase" : "✨ 3D 特別展示")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(AppTheme.earthBrown))
                    
                    Text(LocaleHelper.isEnglish ? "Free" : "免費")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(AppTheme.paddyGreen))
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.secondary)
                .padding(.trailing, 4)
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(AppTheme.cardSurface)
                .shadow(color: Color.black.opacity(0.04), radius: 6, y: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(
                    isCurrent ? AppTheme.paddyGreen : AppTheme.riceGold.opacity(0.5),
                    lineWidth: isCurrent ? 2 : 1
                )
        )
        .contentShape(Rectangle())
    }
    
    // MARK: - Empty Filter State
    
    private var emptyFilterState: some View {
        VStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 36))
                .foregroundStyle(.secondary.opacity(0.6))
            Text(LocaleHelper.isEnglish ? "No dogs match the filter" : "沒有符合篩選條件的狗狗")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
    
    // MARK: - Locked Dog Card (Pale Mint Dashed Outline)
    
    private func lockedDogCard(for dog: Dog) -> some View {
        ZStack(alignment: .topTrailing) {
            VStack(spacing: 8) {
                // Subtle Dashed Contour Outline
                DogOutlineView(
                    dog: dog,
                    size: 76
                )
                .frame(width: 88, height: 88)
                .padding(.top, 12)
                
                // Dog Details: 尚未收留 + Dog Name
                VStack(spacing: 3) {
                    Text(LocaleHelper.isEnglish ? "Not Yet Adopted" : "尚未收留")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(Color(hex: "7A9E9F"))
                        .lineLimit(1)
                    
                    Text(dog.displayName)
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(Color(hex: "9BB7B8"))
                        .lineLimit(1)
                    
                    // Transparent spacing filler to align evenly with unlocked cards that have RarityTagView
                    Text(" ")
                        .font(.caption2)
                        .padding(.top, 2)
                        .opacity(0)
                }
                .padding(.horizontal, 6)
                .padding(.bottom, 12)
            }
            .frame(maxWidth: .infinity)
            
            // Top-Right Delicate Lock Icon
            Image(systemName: "lock.fill")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Color(hex: "AAC3C6"))
                .padding(10)
        }
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(hex: "EAF9FA"))
        )
        .contentShape(Rectangle())
    }
    
    // MARK: - Unlocked 2D Dog Card
    
    private func unlockedDogCard(for dog: Dog, isCurrent: Bool, isAway: Bool = false) -> some View {
        VStack(spacing: 8) {
            // Dog Artwork Stage (2D Pastoral Dog)
            ZStack(alignment: .topTrailing) {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                AppTheme.dogYellow.opacity(0.18),
                                AppTheme.cardSurface
                            ],
                            center: .center,
                            startRadius: 10,
                            endRadius: 45
                        )
                    )
                    .frame(width: 88, height: 88)
                    .overlay(
                        DogVisualView(
                            dog: dog,
                            mood: isCurrent ? viewModel.currentDogMood : .cheerful,
                            size: 70,
                            isAnimated: false
                        )
                    )
                    .shadow(color: Color.black.opacity(0.03), radius: 4)
                
                // Top Badges
                if isCurrent {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(AppTheme.paddyGreen)
                        .background(Circle().fill(Color.white))
                        .offset(x: 4, y: -4)
                } else if isAway {
                    Text(LocaleHelper.isEnglish ? "🌾 In Field" : "🌾 田野中")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.orange)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(
                            Capsule()
                                .fill(Color.orange.opacity(0.18))
                        )
                        .offset(x: 4, y: -4)
                }
            }
            .padding(.top, 12)
            
            // Dog Details
            VStack(spacing: 3) {
                Text(dog.displayName)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                
                Text(dog.displayBreed)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                
                RarityTagView(rarity: dog.rarity)
                    .padding(.top, 2)
            }
            .padding(.horizontal, 6)
            .padding(.bottom, 12)
        }
        .frame(maxWidth: .infinity)
        .opacity(isAway ? 0.85 : 1.0)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(AppTheme.cardSurface)
                .shadow(color: Color.black.opacity(0.04), radius: 6, y: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(
                    isCurrent ? AppTheme.paddyGreen : Color.clear,
                    lineWidth: isCurrent ? 2 : 1
                )
        )
        .contentShape(Rectangle())
    }
}

// MARK: - Dog Detail Sheet

public struct DogDetailSheet: View {
    public let dog: Dog
    @ObservedObject var viewModel: HydrationViewModel
    @ObservedObject var storeManager: StoreKitManager
    @Environment(\.dismiss) private var dismiss
    @State private var showPaywall: Bool = false
    
    public init(
        dog: Dog,
        viewModel: HydrationViewModel,
        storeManager: StoreKitManager
    ) {
        self.dog = dog
        self.viewModel = viewModel
        self.storeManager = storeManager
    }
    
    private var isPro: Bool {
        storeManager.hasPremiumAccess || viewModel.hasPremiumAccess
    }
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    let isProUser = isPro
                    let status = isProUser ? .active : viewModel.dogStatus(for: dog.id)
                    let isCurrent = viewModel.currentDog.id == dog.id
                    
                    // Artwork Stage (2D Dog or 3D Miniature Showcase)
                    if dog.is3DCollectible {
                        ZStack {
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .fill(
                                    RadialGradient(
                                        colors: [
                                            AppTheme.riceGold.opacity(0.25),
                                            AppTheme.cardSurface
                                        ],
                                        center: .center,
                                        startRadius: 30,
                                        endRadius: 130
                                    )
                                )
                                .frame(width: 250, height: 250)
                            
                            Image("CorgiMiniatureDollhouse")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 236, height: 236)
                                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                                .shadow(color: Color.black.opacity(0.18), radius: 10, y: 5)
                                .overlay(
                                    // Subtle Acrylic Glass Reflection
                                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                                        .stroke(
                                            LinearGradient(
                                                colors: [Color.white.opacity(0.7), Color.white.opacity(0.1), Color.clear],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            ),
                                            lineWidth: 1.5
                                        )
                                )
                        }
                        .padding(.top, 12)
                    } else {
                        // 2D Dog Artwork Stage
                        ZStack {
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [
                                            AppTheme.riceGold.opacity(0.22),
                                            Color.clear
                                        ],
                                        center: .center,
                                        startRadius: 20,
                                        endRadius: 95
                                    )
                                )
                                .frame(width: 180, height: 180)
                            
                            DogVisualView(
                                dog: dog,
                                mood: .excited,
                                size: 130,
                                isAnimated: true
                            )
                        }
                        .padding(.top, 12)
                    }
                    
                    // Dog Profile Info
                    VStack(spacing: 12) {
                        HStack(spacing: 8) {
                            Text(dog.displayName)
                                .font(.title2.weight(.black))
                            
                            RarityTagView(rarity: dog.rarity)
                        }
                        
                        if dog.isSpecialCollection {
                            HStack(spacing: 6) {
                                Text(LocaleHelper.isEnglish ? "✨ 3D Special Showcase" : "✨ 3D 特別展示")
                                    .font(.caption2.weight(.bold))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(Capsule().fill(AppTheme.earthBrown))
                                    .accessibilityIdentifier("badge_3d_special_showcase")
                                
                                Text(LocaleHelper.isEnglish ? "Free" : "免費")
                                    .font(.caption2.weight(.bold))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(Capsule().fill(AppTheme.paddyGreen))
                                    .accessibilityIdentifier("badge_free")
                            }
                        }
                        
                        Text(dog.displayDescription)
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        Divider()
                            .padding(.vertical, 4)
                        
                        // Dog Traits Pills
                        HStack(spacing: 10) {
                            traitPill(title: LocaleHelper.isEnglish ? "Breed" : "品種", value: dog.displayBreed)
                            traitPill(title: String(localized: "dog_trait_coat", defaultValue: "Coat"), value: dog.coatColor.title)
                            traitPill(title: String(localized: "dog_trait_ears", defaultValue: "Ears"), value: dog.earType.title)
                        }
                        .padding(.horizontal)
                        
                        if !dog.displayFeatures.isEmpty {
                            HStack(spacing: 6) {
                                Image(systemName: "sparkles")
                                    .foregroundStyle(AppTheme.riceGold)
                                    .font(.caption2)
                                Text("\(LocaleHelper.isEnglish ? "Features: " : "特徵：")\(dog.displayFeatures)")
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(.secondary)
                                    .accessibilityIdentifier("dog_detail_features_text")
                            }
                            .padding(.horizontal)
                        }
                    }
                    
                    // Action Section (Companion Selection)
                    VStack(spacing: 12) {
                        if isCurrent {
                            HStack(spacing: 6) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(AppTheme.paddyGreen)
                                Text(LocalizedStringKey("dog_in_use_status"))
                                    .font(.headline.weight(.bold))
                                    .foregroundStyle(AppTheme.paddyGreen)
                                    .accessibilityIdentifier("dog_in_use_status")
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(AppTheme.paddyGreen.opacity(0.12))
                            )
                            .padding(.horizontal)
                        } else if dog.isSpecialCollection || status == .active || isProUser {
                            Button {
                                AppHaptics.tap()
                                viewModel.selectDog(dog.id)
                                dismiss()
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: "drop.fill")
                                    Text(LocalizedStringKey("dog_select_partner"))
                                }
                                .font(.headline.weight(.bold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .fill(AppTheme.paddyGradient)
                                        .shadow(color: AppTheme.paddyGreen.opacity(0.3), radius: 6, y: 3)
                                )
                            }
                            .accessibilityIdentifier("dog_detail_select_partner_button")
                            .padding(.horizontal)
                        } else if status == .away {
                            VStack(spacing: 6) {
                                HStack(spacing: 6) {
                                    Image(systemName: "leaf.fill")
                                        .foregroundStyle(.orange)
                                    Text(LocaleHelper.isEnglish ? "Currently in the Field" : "正在田野中")
                                        .font(.subheadline.weight(.bold))
                                        .foregroundStyle(.orange)
                                }
                                
                                Text(LocaleHelper.isEnglish
                                    ? "Complete a new daily hydration goal, and they'll return to accompany you! 🐾"
                                    : "完成新的飲水達標，牠就會回來陪你。")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(Color.orange.opacity(0.12))
                            )
                            .padding(.horizontal)
                            .accessibilityIdentifier("dog_detail_away_status")
                        } else {
                            VStack(spacing: 6) {
                                HStack(spacing: 6) {
                                    Image(systemName: "lock.fill")
                                        .foregroundStyle(.secondary)
                                    Text(LocaleHelper.isEnglish ? "Not yet unlocked" : "尚未解鎖")
                                        .font(.subheadline.weight(.bold))
                                        .foregroundStyle(.secondary)
                                }
                                
                                Text(LocaleHelper.isEnglish
                                    ? "Reach daily hydration goals or complete achievements to encounter this dog!"
                                    : "持續達成每日喝水目標或完成成就，就有機會遇見收留牠喔！")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(AppTheme.cardSurface)
                            )
                            .padding(.horizontal)
                        }
                        
                        // Low-cost Social Sharing V1: Share My Pastoral Dog
                        if dog.isSpecialCollection || status == .active || isProUser || status == .away || viewModel.isDogUnlocked(dog) {
                            Button {
                                AppHaptics.tap()
                                let unlockIndex = viewModel.dogUnlockIndex(for: dog.id)
                                let payload = ShareManager.createDogSharePayload(dog: dog, unlockIndex: unlockIndex)
                                ShareManager.presentShareSheet(items: payload.activityItems)
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: "square.and.arrow.up")
                                        .font(.body.weight(.semibold))
                                    Text(LocaleHelper.isEnglish ? "Share My Pastoral Dog 🐕" : "分享我的田園犬 🐕")
                                        .font(.headline.weight(.bold))
                                }
                                .foregroundStyle(AppTheme.paddyGreen)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .fill(AppTheme.paddyGreen.opacity(0.12))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .stroke(AppTheme.paddyGreen.opacity(0.3), lineWidth: 1)
                                )
                            }
                            .accessibilityIdentifier("dog_detail_share_button")
                            .padding(.horizontal)
                        }
                    }
                }
                .padding(.bottom, 28)
            }
            .navigationTitle(dog.displayName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(LocalizedStringKey("btn_close")) { dismiss() }
                        .accessibilityIdentifier("btn_close")
                }
            }
            .onAppear {
                #if DEBUG
                if dog.is3DCollectible {
                    print("Corgi asset exists:", UIImage(named: "CorgiMiniatureDollhouse") != nil)
                }
                #endif
            }
        }
    }
    
    private func traitPill(title: String, value: String) -> some View {
        VStack(spacing: 3) {
            Text(title)
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(AppTheme.cardSurface)
        )
    }
}
