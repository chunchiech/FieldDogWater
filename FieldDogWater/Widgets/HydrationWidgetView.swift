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
    public let progress: Double
    public let dogName: String
    public let dogMoodText: String
    
    public init(
        date: Date = Date(),
        todayAmountML: Double = 1250,
        dailyGoalML: Double = 2000,
        progress: Double = 0.625,
        dogName: String = "Wang Chai",
        dogMoodText: String = "Feeling energetic today!"
    ) {
        self.date = date
        self.todayAmountML = todayAmountML
        self.dailyGoalML = dailyGoalML
        self.progress = progress
        self.dogName = dogName
        self.dogMoodText = dogMoodText
    }
}

public struct FieldDogWaterWidgetEntryView: View {
    public var entry: HydrationWidgetEntry
    @Environment(\.widgetFamily) var family
    
    public var body: some View {
        switch family {
        case .systemSmall:
            smallWidgetView
        case .systemMedium:
            mediumWidgetView
        default:
            mediumWidgetView
        }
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
                Text("\(Int(entry.todayAmountML))")
                    .font(.title2.weight(.black))
                    .foregroundStyle(.primary)
                
                Text("/ \(Int(entry.dailyGoalML)) ml")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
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
                    Text(String(localized: "app_name", defaultValue: "FieldDog Water"))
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
            VStack(alignment: .trailing, spacing: 8) {
                HStack(alignment: .lastTextBaseline, spacing: 2) {
                    Text("\(Int(entry.todayAmountML))")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundStyle(AppTheme.waterBlue)
                    Text("/ \(Int(entry.dailyGoalML)) ml")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                
                HStack(spacing: 4) {
                    Image(systemName: "sparkles")
                        .font(.caption2)
                        .foregroundStyle(AppTheme.riceGold)
                    Text(String.localizedStringWithFormat(String(localized: "widget_progress_format", defaultValue: "Progress: %lld%%"), Int(entry.progress * 100)))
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
