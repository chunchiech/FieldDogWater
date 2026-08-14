//
//  StatisticsView.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI
import Charts

public struct StatisticsView: View {
    @ObservedObject var viewModel: HydrationViewModel
    @ObservedObject var storeManager = StoreKitManager.shared
    @StateObject private var statsVM = StatisticsViewModel()
    
    @State private var showHistoryView = false
    @State private var showChallengesView = false
    @State private var showAchievementsView = false
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // MARK: - Time Range Picker
                    rangePickerSection
                    
                    // MARK: - Quick Navigation Hub (History, Challenges, Achievements)
                    quickNavHub
                    
                    // MARK: - Key Metric Overview Cards
                    keyMetricsGrid
                    
                    // MARK: - Hydration Bar Chart (Swift Charts)
                    hydrationChartCard
                    
                    // MARK: - Drink Category Distribution Chart
                    drinkDistributionCard
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 32)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle("飲水統計")
            .sheet(isPresented: $showHistoryView) {
                NavigationStack {
                    HistoryListView(viewModel: viewModel, storeManager: storeManager)
                }
            }
            .sheet(isPresented: $showChallengesView) {
                NavigationStack {
                    ChallengesView(viewModel: viewModel, storeManager: storeManager)
                }
            }
            .sheet(isPresented: $showAchievementsView) {
                NavigationStack {
                    AchievementsView(viewModel: viewModel, storeManager: storeManager)
                }
            }
        }
    }
    
    // MARK: - Range Picker
    
    private var rangePickerSection: some View {
        HStack(spacing: 6) {
            ForEach(StatsTimeRange.allCases) { range in
                let isSelected = statsVM.selectedRange == range
                let isPro = range.premiumRequired && !storeManager.isPremiumUnlocked
                
                Button {
                    if isPro {
                        AppHaptics.warning()
                        viewModel.showPaywallSheet = true
                    } else {
                        AppHaptics.tap()
                        statsVM.selectedRange = range
                    }
                } label: {
                    HStack(spacing: 3) {
                        Text(range.rawValue)
                            .font(.subheadline.weight(.semibold))
                        
                        if isPro {
                            Image(systemName: "crown.fill")
                                .font(.system(size: 8))
                                .foregroundStyle(AppTheme.riceGold)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(
                        Capsule()
                            .fill(isSelected ? AppTheme.waterBlue : AppTheme.cardSurface)
                    )
                    .foregroundStyle(isSelected ? .white : .primary)
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    // MARK: - Quick Nav Hub
    
    private var quickNavHub: some View {
        HStack(spacing: 10) {
            quickNavTile(icon: "list.bullet.clipboard.fill", title: "歷史紀錄", color: AppTheme.waterBlue) {
                showHistoryView = true
            }
            
            quickNavTile(icon: "flag.checkered", title: "飲水挑戰", color: AppTheme.freshSprout) {
                showChallengesView = true
            }
            
            quickNavTile(icon: "medal.fill", title: "成就徽章", color: AppTheme.riceGold) {
                showAchievementsView = true
            }
        }
    }
    
    private func quickNavTile(icon: String, title: String, color: Color, action: @escaping () -> Void) -> some View {
        Button {
            AppHaptics.tap()
            action()
        } label: {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(color)
                
                Text(title)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.primary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(AppTheme.cardSurface)
                    .shadow(color: Color.black.opacity(0.03), radius: 4, y: 2)
            )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Key Metrics Grid
    
    private var keyMetricsGrid: some View {
        let avgIntake = statsVM.averageDailyIntake(records: viewModel.allRecords, range: statsVM.selectedRange)
        let compRate = statsVM.goalCompletionRate(records: viewModel.allRecords, dailyGoalML: viewModel.dailyGoalML, range: statsVM.selectedRange)
        let totalVolume = viewModel.allRecords.reduce(0.0) { $0 + $1.hydrationAmountML }
        
        return LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            metricCard(title: "日均攝取", value: "\(Int(avgIntake))", unit: "ml", icon: "drop.fill", color: AppTheme.waterBlue)
            metricCard(title: "達標率", value: "\(Int(compRate.rounded()))", unit: "%", icon: "checkmark.circle.fill", color: AppTheme.freshSprout)
            metricCard(title: "當前連續", value: "\(viewModel.currentStreak)", unit: "天", icon: "flame.fill", color: Color.orange)
            metricCard(title: "累計總量", value: String(format: "%.1f", totalVolume / 1000.0), unit: "L", icon: "waterbottle.fill", color: AppTheme.streamCyan)
        }
    }
    
    private func metricCard(title: String, value: String, unit: String, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundStyle(color)
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            HStack(alignment: .lastTextBaseline, spacing: 3) {
                Text(value)
                    .font(.title2.weight(.black))
                    .foregroundStyle(.primary)
                Text(unit)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(AppTheme.cardSurface)
                .shadow(color: Color.black.opacity(0.03), radius: 5, y: 2)
        )
    }
    
    // MARK: - Hydration Bar Chart
    
    private var hydrationChartCard: some View {
        let chartItems = statsVM.chartData(records: viewModel.allRecords, dailyGoalML: viewModel.dailyGoalML, range: statsVM.selectedRange)
        
        return CountrysideHeaderCard(
            title: "飲水趨勢",
            subtitle: "目標 \(Int(viewModel.dailyGoalML)) ml",
            icon: "chart.bar.fill"
        ) {
            VStack(alignment: .leading, spacing: 14) {
                Chart {
                    // Goal Reference Line
                    RuleMark(y: .value("目標", viewModel.dailyGoalML))
                        .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
                        .foregroundStyle(AppTheme.paddyGreen.opacity(0.6))
                    
                    // Daily Hydration Bars
                    ForEach(chartItems) { item in
                        BarMark(
                            x: .value("日期", item.dateFormatted),
                            y: .value("飲水量", item.effectiveML)
                        )
                        .foregroundStyle(
                            item.isGoalReached ?
                            LinearGradient(colors: [AppTheme.freshSprout, AppTheme.paddyGreen], startPoint: .top, endPoint: .bottom) :
                            LinearGradient(colors: [AppTheme.waterLight, AppTheme.waterBlue], startPoint: .top, endPoint: .bottom)
                        )
                        .cornerRadius(6)
                    }
                }
                .frame(height: 180)
                .chartYAxis {
                    AxisMarks(position: .leading) { value in
                        AxisValueLabel {
                            if let intVal = value.as(Int.self) {
                                Text("\(intVal)")
                                    .font(.caption2)
                            }
                        }
                    }
                }
                
                HStack(spacing: 16) {
                    HStack(spacing: 4) {
                        Circle().fill(AppTheme.paddyGreen).frame(width: 8, height: 8)
                        Text("達標天數").font(.caption2).foregroundStyle(.secondary)
                    }
                    HStack(spacing: 4) {
                        Circle().fill(AppTheme.waterBlue).frame(width: 8, height: 8)
                        Text("未達標").font(.caption2).foregroundStyle(.secondary)
                    }
                    HStack(spacing: 4) {
                        Rectangle().fill(AppTheme.paddyGreen.opacity(0.6)).frame(width: 12, height: 2)
                        Text("每日目標線").font(.caption2).foregroundStyle(.secondary)
                    }
                }
            }
        }
    }
    
    // MARK: - Drink Distribution Card
    
    private var drinkDistributionCard: some View {
        let distributionItems = statsVM.drinkDistribution(records: viewModel.allRecords, range: statsVM.selectedRange)
        
        return CountrysideHeaderCard(
            title: "飲品攝取佔比",
            subtitle: "多元健康飲水",
            icon: "chart.pie.fill"
        ) {
            if distributionItems.isEmpty {
                Text("此時段內尚無飲水紀錄")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 16)
            } else {
                VStack(spacing: 14) {
                    // Swift Charts Sector (Donut) Chart
                    Chart(distributionItems) { item in
                        SectorMark(
                            angle: .value("佔比", item.totalML),
                            innerRadius: .ratio(0.6),
                            angularInset: 1.5
                        )
                        .foregroundStyle(item.color)
                        .cornerRadius(4)
                    }
                    .frame(height: 160)
                    
                    // Legend items
                    VStack(spacing: 8) {
                        ForEach(distributionItems) { item in
                            HStack {
                                Circle()
                                    .fill(item.color)
                                    .frame(width: 10, height: 10)
                                
                                Text(item.categoryName)
                                    .font(.caption.weight(.medium))
                                
                                Spacer()
                                
                                Text("\(Int(item.totalML)) ml")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                
                                Text(String(format: "%.1f%%", item.percentage))
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(.primary)
                                    .frame(width: 50, alignment: .trailing)
                            }
                        }
                    }
                }
            }
        }
    }
}
