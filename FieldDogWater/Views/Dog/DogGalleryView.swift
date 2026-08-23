//
//  DogGalleryView.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public struct DogGalleryView: View {
    @ObservedObject var viewModel: HydrationViewModel
    @ObservedObject var storeManager = StoreKitManager.shared
    
    @State private var selectedRarityFilter: DogRarity? = nil
    @State private var selectedDogForDetail: Dog? = nil
    @State private var searchText: String = ""
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    // MARK: - Current Companion Hero
                    currentCompanionCard
                    
                    // MARK: - Filter Bar
                    rarityFilterBar
                    
                    // MARK: - Dog Catalog Grid (100+ Dogs)
                    dogCollectionGrid
                }
                .padding(.horizontal, 18)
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
                if viewModel.currentDog.id == DogCatalog.defaultYellowDog.id {
                    Image("DogHeroHappy")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 90, height: 90)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .shadow(color: Color.black.opacity(0.1), radius: 4, y: 2)
                } else {
                    DogVectorArtView(
                        dog: viewModel.currentDog,
                        mood: viewModel.currentDogMood,
                        size: 90
                    )
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Text(viewModel.currentDog.displayName)
                            .font(.headline.weight(.black))
                        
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
    
    // MARK: - Rarity Filter Bar
    
    private var rarityFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Button {
                    AppHaptics.tap()
                    selectedRarityFilter = nil
                } label: {
                    Text("\(String(localized: "dog_filter_all")) (\(DogCatalog.allDogs.count))")
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(
                            Capsule()
                                .fill(selectedRarityFilter == nil ? AppTheme.paddyGreen : AppTheme.cardSurface)
                        )
                        .foregroundStyle(selectedRarityFilter == nil ? .white : .primary)
                }
                .buttonStyle(.plain)
                
                ForEach(DogRarity.allCases, id: \.self) { rarity in
                    let count = DogCatalog.allDogs.filter { $0.rarity == rarity }.count
                    Button {
                        AppHaptics.tap()
                        selectedRarityFilter = rarity
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: rarity.icon)
                                .font(.system(size: 8))
                            Text("\(rarity.title) (\(count))")
                        }
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(
                            Capsule()
                                .fill(selectedRarityFilter == rarity ? rarity.badgeColor : AppTheme.cardSurface)
                        )
                        .foregroundStyle(selectedRarityFilter == rarity ? .white : .primary)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    // MARK: - Dog Collection Grid
    
    private var dogCollectionGrid: some View {
        let filteredDogs = DogCatalog.allDogs.filter { dog in
            let matchesRarity = selectedRarityFilter == nil || dog.rarity == selectedRarityFilter
            let matchesSearch = searchText.isEmpty || dog.name.localizedCaseInsensitiveContains(searchText) || dog.englishName.localizedCaseInsensitiveContains(searchText)
            return matchesRarity && matchesSearch
        }
        
        return LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 16) {
            ForEach(filteredDogs) { dog in
                let isCurrent = viewModel.currentDog.id == dog.id
                let isLocked = dog.premiumRequired && !storeManager.isPremiumUnlocked
                
                Button {
                    AppHaptics.tap()
                    selectedDogForDetail = dog
                } label: {
                    VStack(spacing: 8) {
                        ZStack(alignment: .topTrailing) {
                            Circle()
                                .fill(AppTheme.cardSurface)
                                .frame(width: 90, height: 90)
                                .overlay(
                                    DogVectorArtView(
                                        dog: dog,
                                        mood: isCurrent ? viewModel.currentDogMood : .cheerful,
                                        size: 75,
                                        isAnimated: false
                                    )
                                )
                                .shadow(color: Color.black.opacity(0.03), radius: 4)
                            
                            if isLocked {
                                PremiumBadge()
                                    .offset(x: 4, y: -4)
                            } else if isCurrent {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.body)
                                    .foregroundStyle(AppTheme.paddyGreen)
                                    .offset(x: 4, y: -4)
                            }
                        }
                        .padding(.top, 10)
                        
                        VStack(spacing: 3) {
                            Text(dog.displayName)
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(.primary)
                                .lineLimit(1)
                            
                            RarityTagView(rarity: dog.rarity)
                        }
                        .padding(.bottom, 10)
                    }
                    .frame(maxWidth: .infinity)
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

// MARK: - Dog Detail Sheet

public struct DogDetailSheet: View {
    public let dog: Dog
    @ObservedObject var viewModel: HydrationViewModel
    @ObservedObject var storeManager: StoreKitManager
    @Environment(\.dismiss) private var dismiss
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Dog Vector Artwork Stage
                    ZStack {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [dog.coatColor.primaryColor.opacity(0.25), Color.clear],
                                    center: .center,
                                    startRadius: 20,
                                    endRadius: 100
                                )
                            )
                            .frame(width: 200, height: 200)
                        
                        DogVectorArtView(
                            dog: dog,
                            mood: .excited,
                            size: 160
                        )
                    }
                    .padding(.top, 12)
                    
                    VStack(spacing: 14) {
                        HStack(spacing: 8) {
                            Text(dog.displayName)
                                .font(.title2.weight(.black))
                            
                            RarityTagView(rarity: dog.rarity)
                        }
                        
                        Text(dog.displayDescription)
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        Divider()
                            .padding(.vertical, 4)
                        
                        // Dog Traits
                        HStack(spacing: 12) {
                            traitPill(title: "Coat", value: dog.coatColor.rawValue)
                            traitPill(title: "Ears", value: dog.earType.rawValue)
                            traitPill(title: "Loyalty", value: "100%")
                        }
                        .padding(.horizontal)
                    }
                    
                    Spacer(minLength: 30)
                    
                    let isCurrent = viewModel.currentDog.id == dog.id
                    let isLocked = dog.premiumRequired && !storeManager.isPremiumUnlocked
                    
                    if isCurrent {
                        Text(LocalizedStringKey("dog_in_use_status"))
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(AppTheme.paddyGreen)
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
                            viewModel.selectDog(dog.id)
                            dismiss()
                        } label: {
                            Text(LocalizedStringKey("dog_select_partner"))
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
            .navigationTitle(dog.displayName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(LocalizedStringKey("btn_close")) { dismiss() }
                }
            }
        }
    }
    
    private func traitPill(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(AppTheme.cardSurface)
        )
    }
}
