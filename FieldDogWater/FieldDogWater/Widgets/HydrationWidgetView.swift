//
//  HydrationWidgetView.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI
import WidgetKit

public struct HydrationWidgetEntry: TimelineEntry {
    public let date: Date
    public let todayAmountML: Double
    public let dailyGoalML: Double
    public let remainingML: Double
    public let progress: Double
    public let dogID: String
    public let dogName: String
    public let dogMoodText: String
    public let isGoalReached: Bool
    
    public init(
        date: Date = Date(),
        todayAmountML: Double = 1250,
        dailyGoalML: Double = 2000,
        dogID: String = DogCatalog.littleWhiteDog.id,
        dogName: String = "小白 (雲朵)",
        dogMoodText: String = "今天元氣滿滿，記得喝水唷！"
    ) {
        self.date = date
        self.todayAmountML = todayAmountML
        self.dailyGoalML = dailyGoalML
        self.remainingML = max(0.0, dailyGoalML - todayAmountML)
        self.progress = dailyGoalML > 0 ? min(1.0, todayAmountML / dailyGoalML) : 0.0
        self.dogID = dogID
        self.dogName = dogName
        self.dogMoodText = dogMoodText
        self.isGoalReached = todayAmountML >= dailyGoalML
    }
    
    public static var placeholder: HydrationWidgetEntry {
        HydrationWidgetEntry()
    }
}

// MARK: - Timeline Provider

public struct HydrationWidgetProvider: TimelineProvider {
    public init() {}
    
    public func placeholder(in context: Context) -> HydrationWidgetEntry {
        .placeholder
    }
    
    public func getSnapshot(in context: Context, completion: @escaping (HydrationWidgetEntry) -> Void) {
        let widgetData = WidgetDataSyncManager.shared.fetchCurrentWidgetData()
        let entry = HydrationWidgetEntry(
            date: Date(),
            todayAmountML: widgetData.todayIntakeML,
            dailyGoalML: widgetData.dailyGoalML,
            dogID: widgetData.dogID,
            dogName: widgetData.dogName,
            dogMoodText: widgetData.isGoalReached ? "今天喝得好飽好滿足！" : "再多喝一口，小狗陪你打卡！"
        )
        completion(entry)
    }
    
    public func getTimeline(in context: Context, completion: @escaping (Timeline<HydrationWidgetEntry>) -> Void) {
        let widgetData = WidgetDataSyncManager.shared.fetchCurrentWidgetData()
        let entry = HydrationWidgetEntry(
            date: Date(),
            todayAmountML: widgetData.todayIntakeML,
            dailyGoalML: widgetData.dailyGoalML,
            dogID: widgetData.dogID,
            dogName: widgetData.dogName,
            dogMoodText: widgetData.isGoalReached ? "今天喝得好飽好滿足！" : "再多喝一口，小狗陪你打卡！"
        )
        // Refresh periodically every 30 minutes
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date().addingTimeInterval(1800)
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
}

// MARK: - Widget Views

public struct FieldDogWaterWidgetEntryView: View {
    public var entry: HydrationWidgetEntry
    @Environment(\.widgetFamily) var family
    
    public var body: some View {
        Group {
            switch family {
            case .systemSmall:
                smallWidgetView
            case .systemMedium:
                mediumWidgetView
            default:
                mediumWidgetView
            }
        }
        .widgetURL(URL(string: "fielddogwater://home"))
    }
    
    // MARK: - Small Widget
    
    private var smallWidgetView: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("🐕 \(entry.dogName)")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AppTheme.paddyGreen)
                    .lineLimit(1)
                Spacer()
                Text("\(Int(entry.progress * 100))%")
                    .font(.caption.weight(.black))
                    .foregroundStyle(AppTheme.waterBlue)
            }
            
            Spacer()
            
            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text("\(Int(entry.todayAmountML))")
                        .font(.title2.weight(.black))
                        .foregroundStyle(.primary)
                    Text("/ \(Int(entry.dailyGoalML)) ml")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                
                if entry.isGoalReached {
                    Text(LocaleHelper.isEnglish ? "Goal Reached! 🎉" : "今日已達標！🎉")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(AppTheme.paddyGreen)
                } else {
                    Text(LocaleHelper.isEnglish ? "Need \(Int(entry.remainingML)) ml" : "再喝 \(Int(entry.remainingML)) ml 達標")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(AppTheme.earthBrown)
                }
            }
            
            // Progress Bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color(uiColor: .tertiarySystemFill))
                        .frame(height: 6)
                    
                    Capsule()
                        .fill(AppTheme.paddyGradient)
                        .frame(width: geo.size.width * min(1.0, max(0.0, entry.progress)), height: 6)
                }
            }
            .frame(height: 6)
        }
        .padding(14)
        .containerBackground(AppTheme.cardSurface, for: .widget)
    }
    
    // MARK: - Medium Widget
    
    private var mediumWidgetView: some View {
        HStack(spacing: 16) {
            // Left Dog Info & Visual
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 4) {
                    Image(systemName: "drop.fill")
                        .foregroundStyle(AppTheme.waterBlue)
                        .font(.caption)
                    Text(String(localized: "app_name", defaultValue: "田園犬喝水"))
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.secondary)
                }
                
                Text("🐕 \(entry.dogName)")
                    .font(.headline.weight(.black))
                    .foregroundStyle(.primary)
                
                Text(LocaleHelper.isEnglish ? "\"\(entry.dogMoodText)\"" : "「\(entry.dogMoodText)」")
                    .font(.caption)
                    .foregroundStyle(AppTheme.paddyGreen)
                    .lineLimit(2)
                
                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            Divider()
            
            // Right Hydration Stats
            VStack(alignment: .trailing, spacing: 6) {
                HStack(alignment: .lastTextBaseline, spacing: 2) {
                    Text("\(Int(entry.todayAmountML))")
                        .font(.system(size: 26, weight: .black, design: .rounded))
                        .foregroundStyle(AppTheme.waterBlue)
                    Text("/ \(Int(entry.dailyGoalML)) ml")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                
                if entry.isGoalReached {
                    Text(LocaleHelper.isEnglish ? "Goal Reached! 🎉" : "今日已達標！🎉")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AppTheme.paddyGreen)
                } else {
                    Text(LocaleHelper.isEnglish ? "Need \(Int(entry.remainingML)) ml" : "再喝 \(Int(entry.remainingML)) ml 達標")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AppTheme.earthBrown)
                }
                
                HStack(spacing: 4) {
                    Image(systemName: "sparkles")
                        .font(.caption2)
                        .foregroundStyle(AppTheme.riceGold)
                    Text("\(Int(entry.progress * 100))%")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.primary)
                }
                
                // Progress Bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color(uiColor: .tertiarySystemFill))
                            .frame(height: 8)
                        
                        Capsule()
                            .fill(AppTheme.paddyGradient)
                            .frame(width: geo.size.width * min(1.0, max(0.0, entry.progress)), height: 8)
                    }
                }
                .frame(height: 8)
                .frame(width: 120)
            }
        }
        .padding(16)
        .containerBackground(AppTheme.cardSurface, for: .widget)
    }
}

// MARK: - Widget Declaration

public struct FieldDogWaterWidget: Widget {
    public let kind: String = "FieldDogWaterWidget"
    
    public init() {}
    
    public var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: HydrationWidgetProvider()) { entry in
            FieldDogWaterWidgetEntryView(entry: entry)
        }
        .configurationDisplayName(LocaleHelper.isEnglish ? "Field Dog Hydration" : "田園犬喝水")
        .description(LocaleHelper.isEnglish ? "Track today's hydration and care for your dog." : "隨時掌握今日喝水進度，陪伴田園犬健康成長。")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
