# 田野犬喝水 (FieldDog Water) 🐕🌾💧

> **可愛、溫暖、專注於中華田園犬（土狗）意象的原創 iOS 喝水習慣養成應用程式**  
> 「喝下一杯水 · 狗狗更開心 · 田野更豐收」

---

## 🌟 產品核心概念 (Product Concept)

《田野犬喝水》（FieldDog Water）是一款以**中華田園犬、鄉村田野、清澈水源與四季作物**為核心意象的 iOS 飲水健康養成 App。

### 🔄 核心循環 (Core Loop)
1. **飲水打卡 (Drink Water)**：一鍵記錄白開水、茶、咖啡、果汁等各類飲品。
2. **狗狗心情升級 (Dog Mood Progression)**：同行田園犬隨水分進度由「口渴」轉為「興奮」、「喝飽歡呼」。
3. **田野作物茁壯 (Field Progression)**：田野大地隨補水量從「荒地」逐漸長出「嫩芽」、「稻花」，直到「金黃豐收」。
4. **維持連續達標 (Maintain Streak)**：建立持續飲水習慣，累計連續天數與解鎖專屬成就。
5. **探索收集 (Unlock & Collect)**：收集 100+ 隻獨具特色之中華田園犬與 20+ 處四季自然田野景緻。

---

## 🏗️ 技術架構與技術棧 (Technology Stack & Architecture)

- **UI 框架**: 100% 原生 **SwiftUI** (支援 iOS 17+ / iOS 18+ / iOS 26+)
- **資料持久化**: **SwiftData** (完全離線本地儲存，零後端，極致隱私保護)
- **圖表可視化**: **Swift Charts** (多維度飲水趨勢柱狀圖、目標參考線、飲品佔比甜甜圈圖)
- **商業化內購**: **StoreKit 2** (訂閱驗證、交易生命週期監聽、權益更新與恢復)
- **定時推播提醒**: **UserNotifications** (農家小狗口吻的溫暖定時飲水提醒)
- **桌面延伸組件**: **WidgetKit** (Small & Medium 動態即時進度小組件)
- **手錶智慧協同**: **WatchConnectivity** (`WCSession` 雙向同步飲水進度與打卡)
- **視覺系統**: 原創向量幾何形狀系統 (`DogVectorArtView` & `FieldVectorSceneView`)，不依賴任何外部有版權之圖片資產。

---

## 📂 專案目錄結構 (Project Structure)

```text
FieldDogWater/
├── FieldDogWater/
│   ├── FieldDogWaterApp.swift         # 應用程式入口，配置 SwiftData ModelContainer
│   ├── ContentView.swift               # 主視圖容器與 SwiftUI Previews
│   │
│   ├── DesignSystem/                   # │   ├── Services/                       # 核心服務層
│   │   ├── StoreKitManager.swift       # StoreKit 2 內購管理器 (月費、年費、終生買斷)
│   │   ├── NotificationManager.swift   # 定時飲水通知與田園小狗文案排程
│   │   ├── StreakManager.swift         # 連續飲水天數與歷史最高天數精確演算
│   │   ├── HydrationCalculator.swift   # 依體重與活動量之飲水估算器 (附醫療免責聲明)
│   │   └── WatchConnectivityManager.swift # Apple Watch 雙向通訊同步
│   │
│   ├── ViewModels/                     # 視圖模型
│   │   ├── HydrationViewModel.swift    # 核心協調器 (打卡、進度、動畫、小狗田野切換)
│   │   └── StatisticsViewModel.swift   # 統計演算與 Swift Charts 數據模型映射
│   │
│   ├── Views/                          # 視圖層
│   │   ├── MainTabView.swift           # 五大主要分頁 (今日、田野、狗狗、統計、設定)
│   │   ├── Home/                       # 今日主頁
│   │   │   ├── HomeView.swift          # 飲水圓環、小狗互動、快捷加水按鈕
│   │   │   ├── WaterProgressView.swift # 波動水槽與圓形進度視圖
│   │   │   └── QuickAddSheet.swift     # 自訂毫升數與 150+ 飲品選擇器
│   │   ├── Field/                      # 田野視圖
│   │   │   ├── FieldView.swift         # 20+ 田野瀏覽器與生長階段里程碑
│   │   │   └── FieldVectorSceneView.swift # 原創向量大地場景渲染系統
│   │   ├── Dog/                        # 狗狗圖鑑
│   │   │   ├── DogGalleryView.swift    # 100+ 隻狗狗展示與稀有度篩選
│   │   │   └── DogVectorArtView.swift  # 動態小狗向量繪製 (毛色/表情/眨眼/搖尾巴)
│   │   ├── Statistics/                 # 統計分頁
│   │   │   ├── StatisticsView.swift    # Swift Charts 趨勢圖、分佈圖與數據卡片
│   │   │   ├── HistoryListView.swift   # 歷史紀錄明細列表
│   │   │   └── RecordEditSheet.swift   # 記錄編輯與刪除 (PRO)
│   │   ├── Challenges/                 # 挑戰與成就
│   │   │   ├── ChallengesView.swift    # 10+ 習慣養成挑戰清單與進度
│   │   │   └── AchievementsView.swift  # 專屬成就徽章牆
│   │   ├── Onboarding/                 # 首次啟動導覽
│   │   │   └── OnboardingFlowView.swift# 4 步引導 (目標估算、通知設定、首隻小狗)
│   │   ├── Settings/                   # 設定視圖
│   │   │   ├── SettingsView.swift      # 目標、通知、自訂飲品設定
│   │   │   ├── GoalCalculatorView.swift# 飲水計算器
│   │   │   └── CustomDrinkEditorView.swift # 自訂飲品建立器
│   │   ├── Paywall/                    # 付費牆
│   │   │   └── PremiumPaywallView.swift# PRO 權益購買、恢復購買與條款
│   │   └── Components/                 # 通用組件 (GlassCard, PremiumBadge, ConfettiView)
│   │
│   ├── Widgets/                        # 小組件
│   │   └── HydrationWidgetView.swift   # WidgetKit Small & Medium 桌面視圖
│   │
│   └── StoreKitConfig/                 # 本地測試配置
│       └── Subscriptions.storekit      # Xcode 內建 StoreKit 測試商品設定檔
│
├── FieldDogWaterTests/                 # 單元測試套件
│   └── FieldDogWaterTests.swift        # 覆蓋補水係數、進度、連勝、自訂飲品等測試
│
└── FieldDogWaterUITests/               # UI 測試套件
    └── FieldDogWaterUITests.swift      # 分頁導覽、快速加水、設定與付費牆互動測試
```

---

## 💎 商業化與 StoreKit 2 架構 (Monetization & StoreKit 2)

本專案採用現代 **StoreKit 2** 架構，絕不鎖定基礎喝水打卡功能，真正做到「免費實用，PRO 賣趣味、美感與深度收集」。

### 🛍️ 商品代碼 (Product IDs)
| 商品 ID | 類型 | 價格定位 | 包含權益 |
| :--- | :--- | :--- | :--- |
| `com.fielddogwater.premium.monthly` | 自動續訂訂閱 | NT$ 90 / 月 | 解鎖全部 PRO 功能 |
| `com.fielddogwater.premium.yearly` | 自動續訂訂閱 | NT$ 690 / 年 *(最划算推薦)* | 解鎖全部 PRO 功能 (約 64 折) |
| `com.fielddogwater.premium.lifetime` | 非消耗性 (一次買斷) | NT$ 1,690 | 終生永久使用所有目前與未來內容 |
| `com.fielddogwater.premium.lifetime` | 非消耗性 (一次買斷) | NT$ 1,690 | 終生永久使用所有目前與未來內容 |

### 🆓 免費版 vs 👑 PRO 版功能劃分
- **免費版 (Free)**:
  - 基礎水分追蹤與每日目標打卡
  - 快捷 +250ml / +350ml / +500ml 及自訂毫升數
  - 6 款常用基礎飲品（水、氣泡水、茶、黑咖啡、牛奶、果汁）
  - 6 隻經典田園小狗（大黃、小黑、小白、花花、阿黃、黑將軍）
  - 2 處基礎田野風光（晨光稻田、金黃麥浪）
  - 7 天飲水趨勢統計圖
  - 基礎連續天數 (Streak) 計算
  - 基礎桌面小組件 (Widget)
- **PRO 版 (Premium)**:
  - **100+ 隻** 原創中華田園犬全解鎖
  - **20+ 處** 四季與自然田野場景全解鎖
  - **150+ 款** 特色飲品庫 + **無限自訂專屬飲品**
  - **10+ 款** 深度飲水挑戰 (無糖週、早起溫水、勻速補水等)
  - 30 天與全部歷史進階趨勢分析、飲品攝取佔比圓餅圖
  - 歷史飲水記錄**自由編輯、時間修改與刪除**

---

## 🧪 測試驗證 (Testing & Validation)

### 執行單元測試
在終端機執行：
```bash
xcodebuild test-without-building \
  -project FieldDogWater.xcodeproj \
  -scheme FieldDogWater \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  -only-testing:FieldDogWaterTests
```

---

## 📋 App Store Connect / Compliance Checklist

本項目已完成技術合規與隱私審計（Technical Compliance & Privacy Audit）。以下將**已自動化處理項目 (AUTOMATABLE)** 與**仍需手動至 Apple Developer / App Store Connect 處理項目 (REQUIRES MANUAL ACTION)** 清楚列出：

### ✅ 已自動化技術實作 (AUTOMATABLE - COMPLETED IN CODEBASE)
- **App 定位與免責聲明**:
  - App 嚴格定位為「日常飲水習慣養成與健康陪伴 (Hydration Habit Tracking & Wellness)」，非醫療器材或診斷治療工具。
  - 所有飲水計算皆標註為參考估算值，並附有標準健康免責聲明。
- **純本地資料儲存與資料刪除**:
  - 全應用無伺服器後端 (No Backend)、無使用者帳號系統 (No Account)。
  - 提供設定中「清除所有本機資料 (Reset All Local Data)」重置按鈕，並清楚說明解除安裝 App 即完全抹除本機資料。
  - 零第三方廣告 SDK、零分析追蹤 SDK、零跨 App 追蹤。
- **StoreKit 2 內購與透明訂閱條款**:
  - 支援月費 (`com.fielddogwater.premium.monthly`)、年費 (`com.fielddogwater.premium.yearly`) 與終身買斷 (`com.fielddogwater.premium.lifetime`)。
  - 動態讀取 StoreKit 本地化價格，清楚標示自動續訂週期與取消規則，附有恢復購買 (Restore Purchases) 功能。
- **內嵌隱私權政策 (In-App Privacy Policy)**:
  - 內建 `PrivacyPolicyView.swift`，於設定與付費牆均可一鍵閱覽。
- **雙語在地化 (Localization)**:
  - 繁體中文 (`zh-Hant`) 與英文 (`en`) 100% 完整支援，無未翻譯硬編碼字串。

---

### ⚠️ 仍需手動處理項目 (REQUIRES MANUAL APPLE DEVELOPER / APP STORE CONNECT ACTION)

| 項目 | 狀態標籤 | 說明與指引 |
| :--- | :---: | :--- |
| **1. Apple Developer 帳號登入與憑證** | `MANUAL ACTION` | 開發者需登入 [developer.apple.com](https://developer.apple.com) 配置 App ID 簽署憑證與 Provisioning Profile。 |
| **2. App Store Connect 建立 App 記錄** | `MANUAL ACTION` | **Bundle ID**: `com.andy.myai.FieldDogWater`<br>**主要語言**: 繁體中文 (Traditional Chinese) / 英文 (English)<br>**SKU**: 由開發者自訂（如 `FDW_IOS_001`）。 |
| **3. In-App Purchase 商品與訂閱群組設定** | `MANUAL ACTION` | 在 App Store Connect「App 內購買項目」中手動新增：<br>1. 訂閱群組：`FieldDog PRO Subscriptions`<br>2. 月費訂閱：`com.fielddogwater.premium.monthly`<br>3. 年費訂閱：`com.fielddogwater.premium.yearly`<br>4. 非消耗性買斷：`com.fielddogwater.premium.lifetime`<br>*(需上傳審查螢幕截圖與定價等級)* |
| **4. App 隱私權問卷 (App Privacy Details)** | `MANUAL ACTION` | 在 App Store Connect 填寫問卷：<br>- **是否收集資料**: 選擇「我們不會從此 App 收集資料」。<br>- **無追蹤**: 勾選不使用追蹤 ID 或廣告識別碼。 |
| **5. 隱私權政策與支援 URL (Privacy & Support URLs)** | `MANUAL ACTION` | 開發者需提供公開可訪問的網址：<br>- **Privacy Policy URL**: `https://fielddogwater.app/privacy` *(請替換為開發者實際主機)*<br>- **Support URL**: `https://fielddogwater.app/support` *(請替換為實際客服網址)* |
| **6. App Store 宣傳螢幕截圖 (Screenshots)** | `MANUAL ACTION` | 需準備 6.7 吋 iPhone (如 iPhone 17 Pro Max) 與 6.3 吋 iPhone 螢幕截圖，呈現：主畫面小狗喝水、田野成長、飲品庫、統計圖表與 PRO 功能。 |
| **7. App Review 審查備註 (Review Notes)** | `MANUAL ACTION` | 可提供審查人員說明：<br>*"FieldDog Water is an on-device hydration habit tracker. No accounts or remote backends are used."* |

---

## 🔮 未來路線規劃 (Future Roadmap)

- [ ] **watchOS 獨立 Companion App**: 原生 watchOS UI，支援在手錶錶盤複雜功能 (Complications) 一鍵記錄飲水。
- [ ] **Interactive Widgets & Live Activities**: iOS 17+ 桌面小組件直接點擊 `+250ml` 免開 App 記錄，鎖定畫面即時動態 (Live Activity) 顯示小狗喝水進度。
- [ ] **自訂小狗飾品與帽子**: 完成特定挑戰解鎖斗笠、草帽、紅領巾、鈴鐺項圈等配件。
- [ ] **四季動態天氣音效**: 下雨天田野有淅淅瀝瀝的雨聲、夏夜有蟬鳴蛙叫等白噪音放鬆功能。

