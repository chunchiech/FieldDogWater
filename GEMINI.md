# FieldDogWater — Project-Specific Rules

## Platform Layout
- **iOS**: `FieldDogWater/` & `IOS/` (SwiftUI, SwiftData offline storage, Swift Charts, StoreKit 2, UserNotifications, WidgetKit, WatchConnectivity `WCSession`).
- **Android**: `Android/` (Kotlin + Jetpack Compose + Play Billing).
- **Original Vector Art**: Keep procedural SwiftUI/Compose vector rendering (`DogVectorArtView`, `FieldVectorSceneView`); never replace with external raster images.

## Protected Files & Compliance (Require Explicit Approval)
- **Monetization**: `StoreKitManager.swift`, `PlayBillingRepository.kt`, product IDs, subscription/lifetime entitlements, and `restorePurchases`.
- **Persistence & Health Copy**: SwiftData `@Model` schemas, `StreakManager.swift` history compatibility, and the medical disclaimer in `HydrationCalculator.swift`.

## Test Commands
- **iOS Targeted**: `xcodebuild test -quiet -project FieldDogWater/FieldDogWater.xcodeproj -scheme FieldDogWater -only-testing:FieldDogWaterTests/<TestClass>`
- **Android Targeted**: `./gradlew :app:testDebugUnitTest --offline -q --tests "<Class>"`
