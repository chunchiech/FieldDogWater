//
//  MainTabView.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI
import SwiftData

public struct MainTabView: View {
    @StateObject var viewModel = HydrationViewModel()
    @StateObject var storeManager = StoreKitManager.shared
    @Environment(\.modelContext) private var modelContext
    
    @State private var selectedTab: Int = 0
    
    public var body: some View {
        Group {
            if let profile = viewModel.userProfile, !profile.onboardingCompleted {
                OnboardingFlowView(viewModel: viewModel)
            } else {
                TabView(selection: $selectedTab) {
                    HomeView(viewModel: viewModel)
                        .tabItem {
                            Label(LocalizedStringKey("tab_today"), systemImage: "drop.fill")
                        }
                        .tag(0)
                        .accessibilityIdentifier("Tab_Today")
                    
                    FieldView(viewModel: viewModel, storeManager: storeManager)
                        .tabItem {
                            Label(LocalizedStringKey("tab_field"), systemImage: "leaf.fill")
                        }
                        .tag(1)
                        .accessibilityIdentifier("Tab_Field")
                    
                    DogGalleryView(viewModel: viewModel, storeManager: storeManager)
                        .tabItem {
                            Label(LocalizedStringKey("tab_dogs"), systemImage: "dog.fill")
                        }
                        .tag(2)
                        .accessibilityIdentifier("Tab_Dogs")
                    
                    StatisticsView(viewModel: viewModel)
                        .tabItem {
                            Label(LocalizedStringKey("tab_statistics"), systemImage: "chart.bar.fill")
                        }
                        .tag(3)
                        .accessibilityIdentifier("Tab_Statistics")
                    
                    SettingsView(viewModel: viewModel)
                        .tabItem {
                            Label(LocalizedStringKey("tab_mine"), systemImage: "gearshape.fill")
                        }
                        .tag(4)
                        .accessibilityIdentifier("Tab_Settings")
                }
                .tint(AppTheme.waterBlue)
            }
        }
        .onAppear {
            viewModel.setModelContext(modelContext)
            RewardedAdManager.shared.startSDK()
            Task {
                await storeManager.updatePurchasedProducts()
            }
        }
        .onChange(of: storeManager.isPremiumUnlocked) { _, _ in
            viewModel.syncDogUnlockState()
        }
        .onReceive(NotificationCenter.default.publisher(for: .premiumEntitlementDidChange)) { _ in
            viewModel.syncDogUnlockState()
        }
    }
}
