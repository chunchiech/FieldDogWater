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
        #if DEBUG
        let _ = {
            print("[PRO UI DEBUG] StatisticsView isPremiumUnlocked = \(storeManager.isPremiumUnlocked), instance = \(Unmanaged.passUnretained(storeManager).toOpaque())")
        }()
        #endif
        return NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // MARK: - Today Hydration Quick Status
                    todayOverviewCard
                    
                    // MARK: - Companion Mascot & Pastoral Growth Summary
                    pastoralSummaryBanner
                    
                    // MARK: - Time Range Picker (Week / Month / All)
                    rangePickerSection
                    
                    // MARK: - Quick Navigation Hub (History, Challenges, Achievements)
                    quickNavHub
                    
                    // MARK: - Key Metric Overview Cards (Avg, Goal Rate, Streaks, Highest)
                    keyMetricsGrid
                    
                    // MARK: - Calendar History View (Month View with Daily Status, Goal Achievement & Streak)
                    CalendarHistoryView(viewModel: viewModel, statsVM: statsVM)
                    
                    // MARK: - Hydration Bar Chart (Swift Charts)
                    hydrationChartCard
                    
                    // MARK: - Drink Category Distribution Chart
                    drinkDistributionCard
                    
                    // MARK: - Non-Medical Disclaimer Footer
                    Text(LocalizedStringKey("stats_medical_footer"))
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                        .padding(.top, 4)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 32)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle(LocalizedStringKey("stats_nav_title"))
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
                AchievementsView(viewModel: viewModel, storeManager: storeManager)
            }
        }
    }
    
    // MARK: - Today Hydration Quick Status Card
    
    private var todayOverviewCard: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(LocalizedStringKey("stats_today_intake_label"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text(viewModel.formatVolumeNumber(ml: viewModel.todayEffectiveHydrationML))
                        .font(.title2.weight(.black))
                        .foregroundStyle(AppTheme.waterBlue)
                    Text("/ \(viewModel.formatVolume(ml: viewModel.dailyGoalML))")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(LocalizedStringKey("stats_today_progress_label"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("\(viewModel.progressPercentageInt)%")
                    .font(.title2.weight(.black))
                    .foregroundStyle(viewModel.progress >= 1.0 ? AppTheme.paddyGreen : AppTheme.waterBlue)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(AppTheme.cardSurface)
                .shadow(color: Color.black.opacity(0.03), radius: 5, y: 2)
        )
    }
    
    // MARK: - Companion Mascot & Field Growth Banner
    
    private var pastoralSummaryBanner: some View {
        let reached = statsVM.completedDaysCount(records: viewModel.allRecords, dailyGoalML: viewModel.dailyGoalML, range: statsVM.selectedRange)
        let total = statsVM.totalDaysCount(range: statsVM.selectedRange)
        let growth = statsVM.fieldGrowthContribution(records: viewModel.allRecords, dailyGoalML: viewModel.dailyGoalML, range: statsVM.selectedRange)
        
        return HStack(spacing: 16) {
            DogVisualView(
                dog: viewModel.currentDog,
                mood: viewModel.currentDogMood,
                size: 72,
                isAnimated: true
            )
            
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 6) {
                    Text(LocalizedStringKey("stats_companion_cheer_title"))
                        .font(.headline.weight(.black))
                        .foregroundStyle(.primary)
                    
                    Text("(\(viewModel.currentDog.displayName))")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(AppTheme.paddyGreen)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .layoutPriority(1)
                }
                
                Text(String.localizedStringWithFormat(String(localized: "stats_period_summary_format", defaultValue: "Goal Reached: %lld / %lld Days"), reached, total))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                
                HStack(spacing: 8) {
                    HStack(spacing: 3) {
                        Image(systemName: "leaf.fill")
                            .font(.system(size: 10))
                            .foregroundStyle(AppTheme.freshSprout)
                        
                        Text(String.localizedStringWithFormat(String(localized: "stats_field_growth_impact_format", defaultValue: "🌱 Field Growth +%lld%%"), growth))
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(AppTheme.paddyGreen)
                    }
                    
                    HStack(spacing: 3) {
                        Image(systemName: "pawprint.fill")
                            .font(.system(size: 10))
                            .foregroundStyle(AppTheme.dogYellow)
                        
                        Text(String.localizedStringWithFormat(String(localized: "stats_dog_collection_format", defaultValue: "🐶 %lld/%lld dogs unlocked"), viewModel.unlockedDogsCount, viewModel.totalDogsCount))
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(AppTheme.terracotta)
                    }
                }
            }
            
            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(AppTheme.cardSurface)
                .shadow(color: Color.black.opacity(0.04), radius: 8, y: 3)
        )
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
                        Text(range.title)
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
            quickNavTile(icon: "list.bullet.clipboard.fill", title: String(localized: "stats_history_title"), color: AppTheme.waterBlue) {
                showHistoryView = true
            }
            
            quickNavTile(icon: "flag.checkered", title: String(localized: "challenges_nav_title"), color: AppTheme.freshSprout) {
                showChallengesView = true
            }
            
            quickNavTile(icon: "medal.fill", title: String(localized: "achievements_nav_title"), color: AppTheme.riceGold) {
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
        let streak = statsVM.calculatedStreak(records: viewModel.allRecords, dailyGoalML: viewModel.dailyGoalML)
        let highestDay = statsVM.highestDailyIntake(records: viewModel.allRecords, range: statsVM.selectedRange)
        let isPro = storeManager.isPremiumUnlocked
        
        return LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            metricCard(title: String(localized: "stats_daily_average"), value: viewModel.formatVolumeNumber(ml: avgIntake), unit: viewModel.volumeUnit.symbol, icon: "drop.fill", color: AppTheme.waterBlue)
            metricCard(title: String(localized: "stats_completion_rate"), value: "\(Int(compRate.rounded()))", unit: "%", icon: "checkmark.circle.fill", color: AppTheme.freshSprout)
            metricCard(title: String(localized: "stats_current_streak", defaultValue: "Current Streak"), value: "\(streak.current)", unit: String(localized: "unit_streak_days_format").replacingOccurrences(of: "%lld ", with: ""), icon: "flame.fill", color: Color.orange)
            metricCard(title: String(localized: "stats_longest_streak", defaultValue: "Longest Streak"), value: "\(max(streak.longest, viewModel.userProfile?.longestStreak ?? 0))", unit: String(localized: "unit_streak_days_format").replacingOccurrences(of: "%lld ", with: ""), icon: "trophy.fill", color: AppTheme.riceGold)
            
            // Premium Pro Metric Cards (Highest Single Day & Total Volume)
            if statsVM.selectedRange != .sevenDays || isPro {
                metricCard(title: String(localized: "stats_highest_single_day", defaultValue: "Highest Daily"), value: viewModel.formatVolumeNumber(ml: highestDay), unit: viewModel.volumeUnit.symbol, icon: "star.fill", color: AppTheme.terracotta)
                metricCard(title: String(localized: "stats_total_intake"), value: String(format: "%.1f", viewModel.allRecords.reduce(0.0) { $0 + $1.hydrationAmountML } / 1000.0), unit: "L", icon: "waterbottle.fill", color: AppTheme.streamCyan)
            }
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
            title: String(localized: "stats_chart_trend"),
            subtitle: "\(String(localized: "stats_target_line")) \(viewModel.formatVolume(ml: viewModel.dailyGoalML))",
            icon: "chart.bar.fill"
        ) {
            VStack(alignment: .leading, spacing: 14) {
                Chart {
                    // Goal Reference Line
                    RuleMark(y: .value("Goal", viewModel.dailyGoalML))
                        .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
                        .foregroundStyle(AppTheme.paddyGreen.opacity(0.6))
                    
                    // Daily Hydration Bars
                    ForEach(chartItems) { item in
                        BarMark(
                            x: .value("Date", item.dateFormatted),
                            y: .value("Hydration", item.effectiveML)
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
                        Text(LocalizedStringKey("stats_completed_days")).font(.caption2).foregroundStyle(.secondary)
                    }
                    HStack(spacing: 4) {
                        Circle().fill(AppTheme.waterBlue).frame(width: 8, height: 8)
                        Text(LocalizedStringKey("stats_target_line")).font(.caption2).foregroundStyle(.secondary)
                    }
                }
            }
        }
    }
    
    // MARK: - Drink Distribution Card
    
    private var drinkDistributionCard: some View {
        let distributionItems = statsVM.drinkDistribution(records: viewModel.allRecords, range: statsVM.selectedRange)
        
        return CountrysideHeaderCard(
            title: String(localized: "stats_chart_distribution"),
            subtitle: String(localized: "app_tagline"),
            icon: "chart.pie.fill"
        ) {
            if distributionItems.isEmpty {
                Text(LocalizedStringKey("history_empty"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 16)
            } else {
                VStack(spacing: 14) {
                    // Swift Charts Sector (Donut) Chart
                    Chart(distributionItems) { item in
                        SectorMark(
                            angle: .value("Share", item.totalML),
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
                                
                                Text(viewModel.formatVolume(ml: item.totalML))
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
