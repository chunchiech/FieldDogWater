//
//  MainTabView.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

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
                    
                    FieldView(viewModel: viewModel)
                        .tabItem {
                            Label(LocalizedStringKey("tab_field"), systemImage: "leaf.fill")
                        }
                        .tag(1)
                    
                    DogGalleryView(viewModel: viewModel)
                        .tabItem {
                            Label(LocalizedStringKey("tab_dogs"), systemImage: "dog.fill")
                        }
                        .tag(2)
                    
                    StatisticsView(viewModel: viewModel)
                        .tabItem {
                            Label(LocalizedStringKey("tab_statistics"), systemImage: "chart.bar.fill")
                        }
                        .tag(3)
                }
                .tint(AppTheme.waterBlue)
            }
        }
        .onAppear {
            viewModel.setModelContext(modelContext)
        }
    }
}
