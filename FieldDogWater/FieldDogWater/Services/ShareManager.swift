//
//  ShareManager.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/10/5.
//

import SwiftUI
import UIKit

// MARK: - App Constants

public enum AppConstants {
    /// App Store URL for Traditional Chinese (Taiwan Store)
    public static let appStoreURLTW = URL(string: "https://apps.apple.com/tw/app/fielddogwater-water-tracker/id6804364875")!
    
    /// App Store URL for English (US Store)
    public static let appStoreURLUS = URL(string: "https://apps.apple.com/us/app/fielddogwater-water-tracker/id6804364875")!
    
    /// App Store URL alias for Traditional Chinese
    public static var appStoreURLZH: URL { appStoreURLTW }
    
    /// App Store URL alias for English
    public static var appStoreURLEN: URL { appStoreURLUS }

    /// Returns the localized App Store URL based on language preference (defaults to English / US Store)
    public static func appStoreURL(isEnglish: Bool) -> URL {
        return isEnglish ? appStoreURLUS : appStoreURLTW
    }

    /// Official App Store URL for FieldDogWater, dynamically chosen based on current app language (defaults to English)
    public static var appStoreURL: URL {
        return appStoreURL(isEnglish: LocaleHelper.isEnglish)
    }
    
    /// Official Support and Documentation Portal
    public static let supportURL = URL(string: "https://chunchiech.github.io/FieldDogWater-Support/")!
}

// MARK: - Share Payload

public struct SharePayload: Identifiable {
    public let id = UUID()
    public let image: UIImage?
    public let text: String
    public let url: URL
    
    public init(image: UIImage?, text: String, url: URL = AppConstants.appStoreURL) {
        self.image = image
        self.text = text
        self.url = url
    }
    
    public var activityItems: [Any] {
        var items: [Any] = []
        if let image = image {
            items.append(image)
        }
        items.append(text)
        items.append(url)
        return items
    }
}

// MARK: - Dog Share Card View

public struct DogShareCardView: View {
    public let dog: Dog
    public let unlockIndex: Int
    
    public init(dog: Dog, unlockIndex: Int) {
        self.dog = dog
        self.unlockIndex = unlockIndex
    }
    
    public var body: some View {
        VStack(spacing: 0) {
            // Header Bar
            HStack(spacing: 6) {
                Image(systemName: "drop.fill")
                    .foregroundStyle(AppTheme.waterBlue)
                    .font(.caption)
                Text("FieldDogWater")
                    .font(.caption.weight(.black))
                    .foregroundStyle(.primary)
                Spacer()
                Text(LocaleHelper.isEnglish ? "Rural Puppy Hydration" : "田園犬喝水提醒")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
            .padding(.bottom, 10)
            
            // Visual Stage
            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(
                        RadialGradient(
                            colors: [
                                dog.is3DCollectible ? AppTheme.riceGold.opacity(0.3) : AppTheme.riceGold.opacity(0.2),
                                AppTheme.cardSurface
                            ],
                            center: .center,
                            startRadius: 20,
                            endRadius: 110
                        )
                    )
                    .frame(width: 220, height: 220)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(AppTheme.riceGold.opacity(0.3), lineWidth: 1)
                    )
                
                if dog.is3DCollectible {
                    Image("CorgiMiniatureDollhouse")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 200, height: 200)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .shadow(color: Color.black.opacity(0.15), radius: 6, y: 3)
                } else {
                    DogVisualView(
                        dog: dog,
                        mood: .excited,
                        size: 150,
                        isAnimated: false
                    )
                }
            }
            .padding(.vertical, 8)
            
            // Dog Info
            VStack(spacing: 6) {
                HStack(spacing: 8) {
                    Text(dog.displayName)
                        .font(.title2.weight(.black))
                        .foregroundStyle(.primary)
                    RarityTagView(rarity: dog.rarity)
                }
                
                // "我的第 X 隻田園犬" / "Special Showcase Dog"
                Text(cardSubtitle)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AppTheme.paddyGreen)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(
                        Capsule().fill(AppTheme.paddyGreen.opacity(0.12))
                    )
                
                if !dog.displayFeatures.isEmpty {
                    Text("「\(dog.displayFeatures)」")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .padding(.horizontal, 24)
                        .padding(.top, 2)
                }
            }
            
            Spacer()
            
            // Bottom Slogan & Footer
            VStack(spacing: 6) {
                Divider()
                    .padding(.horizontal, 20)
                
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(LocaleHelper.isEnglish ? "Drink water daily, meet a pastoral dog 🌾" : "每天喝水，遇見一隻田園犬 🌾")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.primary)
                        Text(LocaleHelper.isEnglish ? "FieldDogWater · Rural Puppy Hydration Tracker" : "FieldDogWater · 田園犬喝水提醒")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "pawprint.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(AppTheme.riceGold)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }
        }
        .frame(width: 340, height: 460)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color(uiColor: .systemBackground))
                .shadow(color: Color.black.opacity(0.08), radius: 12, y: 4)
        )
    }
    
    public var cardSubtitle: String {
        if dog.isSpecialCollection {
            return LocaleHelper.isEnglish ? "✨ Special Showcase · My Pastoral Dog" : "✨ 特別展示 · 我的第 \(unlockIndex) 隻田園犬"
        } else {
            return LocaleHelper.isEnglish ? "My \(ShareManager.ordinalString(for: unlockIndex)) Pastoral Dog" : "我的第 \(unlockIndex) 隻田園犬"
        }
    }
}

// MARK: - Goal Share Card View

public struct GoalShareCardView: View {
    public let intakeML: Double
    public let goalML: Double
    public let companionDog: Dog
    public let volumeUnit: VolumeUnit
    
    public init(
        intakeML: Double,
        goalML: Double,
        companionDog: Dog,
        volumeUnit: VolumeUnit = .ml
    ) {
        self.intakeML = intakeML
        self.goalML = goalML
        self.companionDog = companionDog
        self.volumeUnit = volumeUnit
    }
    
    public var body: some View {
        VStack(spacing: 0) {
            // Header Bar
            HStack(spacing: 6) {
                Image(systemName: "drop.fill")
                    .foregroundStyle(AppTheme.waterBlue)
                    .font(.caption)
                Text("FieldDogWater")
                    .font(.caption.weight(.black))
                    .foregroundStyle(.primary)
                Spacer()
                Text(LocaleHelper.isEnglish ? "Rural Puppy Hydration" : "田園犬喝水提醒")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
            .padding(.bottom, 10)
            
            // Goal Reached Banner
            VStack(spacing: 4) {
                Text(LocaleHelper.isEnglish ? "💧 Today's Goal Reached!" : "💧 今日飲水達標！")
                    .font(.title2.weight(.black))
                    .foregroundStyle(AppTheme.waterBlue)
                
                // Intake / Goal
                Text("\(formatVolume(intakeML)) / \(formatVolume(goalML)) \(volumeUnit.symbol)")
                    .font(.system(size: 26, weight: .heavy, design: .rounded))
                    .foregroundStyle(.primary)
            }
            .padding(.vertical, 8)
            
            // Dog Visual
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                AppTheme.freshSprout.opacity(0.25),
                                AppTheme.cardSurface
                            ],
                            center: .center,
                            startRadius: 20,
                            endRadius: 90
                        )
                    )
                    .frame(width: 170, height: 170)
                
                if companionDog.is3DCollectible {
                    Image("CorgiMiniatureDollhouse")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 150, height: 150)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .shadow(color: Color.black.opacity(0.15), radius: 6, y: 3)
                } else {
                    DogVisualView(
                        dog: companionDog,
                        mood: .fullyHydrated,
                        size: 130,
                        isAnimated: false
                    )
                }
            }
            .padding(.vertical, 4)
            
            // Companion Accompany text
            VStack(spacing: 4) {
                Text(LocaleHelper.isEnglish
                    ? "🐕 \(companionDog.displayName) helped me reach today's hydration goal"
                    : "🐕 \(companionDog.displayName) 陪我完成今天的飲水目標")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
            }
            .padding(.top, 6)
            
            Spacer()
            
            // Bottom Slogan & Footer
            VStack(spacing: 6) {
                Divider()
                    .padding(.horizontal, 20)
                
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(LocaleHelper.isEnglish ? "Drink water daily, meet a pastoral dog 🌾" : "每天喝水，遇見一隻田園犬 🌾")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.primary)
                        Text(LocaleHelper.isEnglish ? "FieldDogWater · Rural Puppy Hydration Tracker" : "FieldDogWater · 田園犬喝水提醒")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "sparkles")
                        .font(.system(size: 16))
                        .foregroundStyle(AppTheme.riceGold)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }
        }
        .frame(width: 340, height: 460)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color(uiColor: .systemBackground))
                .shadow(color: Color.black.opacity(0.08), radius: 12, y: 4)
        )
    }
    
    private func formatVolume(_ ml: Double) -> String {
        switch volumeUnit {
        case .ml:
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            return formatter.string(from: NSNumber(value: Int(round(ml)))) ?? "\(Int(round(ml)))"
        case .flOz:
            let oz = ml / 29.5735
            return String(format: "%.1f", oz)
        }
    }
}

// MARK: - Share Manager Service

public enum ShareManager {
    
    public static func ordinalString(for index: Int) -> String {
        if LocaleHelper.isEnglish {
            let remainder100 = index % 100
            if remainder100 >= 11 && remainder100 <= 13 {
                return "\(index)th"
            }
            switch index % 10 {
            case 1: return "\(index)st"
            case 2: return "\(index)nd"
            case 3: return "\(index)rd"
            default: return "\(index)th"
            }
        } else {
            return "第 \(index) 隻"
        }
    }
    
    @MainActor
    public static func renderView<V: View>(_ view: V, size: CGSize = CGSize(width: 340, height: 460)) -> UIImage? {
        let renderer = ImageRenderer(content: view.frame(width: size.width, height: size.height))
        renderer.scale = 2.0
        if let image = renderer.uiImage {
            return image
        }
        
        let controller = UIHostingController(rootView: view.frame(width: size.width, height: size.height))
        guard let targetView = controller.view else { return nil }
        targetView.bounds = CGRect(origin: .zero, size: size)
        targetView.backgroundColor = .clear
        
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2.0
        let uiRenderer = UIGraphicsImageRenderer(size: size, format: format)
        return uiRenderer.image { _ in
            targetView.drawHierarchy(in: targetView.bounds, afterScreenUpdates: true)
        }
    }
    
    @MainActor
    public static func createDogSharePayload(dog: Dog, unlockIndex: Int, isEnglish: Bool = LocaleHelper.isEnglish) -> SharePayload {
        let card = DogShareCardView(dog: dog, unlockIndex: unlockIndex)
        let image = renderView(card)
        let shareText = isEnglish
            ? "Meet my rural companion \"\(dog.displayName)\"! Drink water daily, meet a pastoral dog 🌾\nDownload FieldDogWater:"
            : "「\(dog.displayName)」是我的陪伴田園犬！每天喝水，遇見一隻田園犬 🌾\n下載 FieldDogWater 田園犬喝水提醒："
        return SharePayload(image: image, text: shareText, url: AppConstants.appStoreURL(isEnglish: isEnglish))
    }
    
    @MainActor
    public static func createGoalSharePayload(
        intakeML: Double,
        goalML: Double,
        dog: Dog,
        volumeUnit: VolumeUnit = .ml,
        isEnglish: Bool = LocaleHelper.isEnglish
    ) -> SharePayload {
        let card = GoalShareCardView(intakeML: intakeML, goalML: goalML, companionDog: dog, volumeUnit: volumeUnit)
        let image = renderView(card)
        
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        let intakeFormatted: String
        let goalFormatted: String
        switch volumeUnit {
        case .ml:
            intakeFormatted = formatter.string(from: NSNumber(value: Int(round(intakeML)))) ?? "\(Int(round(intakeML)))"
            goalFormatted = formatter.string(from: NSNumber(value: Int(round(goalML)))) ?? "\(Int(round(goalML)))"
        case .flOz:
            intakeFormatted = String(format: "%.1f", intakeML / 29.5735)
            goalFormatted = String(format: "%.1f", goalML / 29.5735)
        }
        
        let shareText = isEnglish
            ? "💧 Today's Hydration Goal Reached! \(intakeFormatted) / \(goalFormatted) \(volumeUnit.symbol)\n🐕 \(dog.displayName) helped me reach today's hydration goal! Drink water daily, meet a pastoral dog 🌾\nDownload FieldDogWater:"
            : "💧 今日飲水達標！\(intakeFormatted) / \(goalFormatted) \(volumeUnit.symbol)\n🐕 \(dog.displayName) 陪我完成今天的飲水目標！每天喝水，遇見一隻田園犬 🌾\n下載 FieldDogWater 田園犬喝水提醒："
        
        return SharePayload(image: image, text: shareText, url: AppConstants.appStoreURL(isEnglish: isEnglish))
    }
    
    @MainActor
    public static func presentShareSheet(items: [Any]) {
        guard let windowScene = UIApplication.shared.connectedScenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene ?? UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootVC = windowScene.windows.first(where: { $0.isKeyWindow })?.rootViewController else {
            return
        }
        
        var topController = rootVC
        while let presented = topController.presentedViewController {
            topController = presented
        }
        
        let activityVC = UIActivityViewController(activityItems: items, applicationActivities: nil)
        if let popover = activityVC.popoverPresentationController {
            popover.sourceView = topController.view
            popover.sourceRect = CGRect(x: topController.view.bounds.midX, y: topController.view.bounds.midY, width: 0, height: 0)
            popover.permittedArrowDirections = []
        }
        
        topController.present(activityVC, animated: true)
    }
}

// MARK: - SwiftUI Representable Wrapper

public struct ActivityViewControllerRepresentable: UIViewControllerRepresentable {
    public let items: [Any]
    public var activities: [UIActivity]? = nil
    
    public init(items: [Any], activities: [UIActivity]? = nil) {
        self.items = items
        self.activities = activities
    }
    
    public func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: activities)
        if let popover = controller.popoverPresentationController {
            popover.sourceView = controller.view
            popover.sourceRect = CGRect(x: controller.view.bounds.midX, y: controller.view.bounds.midY, width: 0, height: 0)
            popover.permittedArrowDirections = []
        }
        return controller
    }
    
    public func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
