# FieldDogWater Android — UI Polish Phase 2 驗收報告

**執行時間**: 2026-11-21  
**驗收基準**: 以 iOS 2.0 視覺為基準，保留 Android 原生 Compose 操作體驗  
**狀態**: 驗收完成，待人工確認 (Strictly Zero Git Commit / Git Push)

---

## 執行摘要

本階段針對 FieldDogWater Android 進行「UI Polish Phase 2 精緻化」，主要聚焦於：
1. **狗狗縮圖精緻化**：校正不同狗狗角色（立耳、半立耳、垂耳）的視覺中心與縮圖比例（+11%～+15%），統一全 App 縮圖容器、圓形漸層背景與留白，杜絕耳朵、尾巴、腳掌與道具裁切。
2. **統計頁卡片對齊**：全面重構「飲水歷史紀錄」與「挑戰」等導航磁貼及關鍵指標網格，實現等寬兩欄/三欄 Grid、統一內外間距、使用 `IntrinsicSize.Max` 確保等高、統一 18dp 圖示與嚴格文字基線對齊。
3. **全頁面精緻化**：統一圓角、光澤陰影、階層排版與深淺色模式。
4. **全套測試與雙版本打包驗證**：313 項單元測試 100% 通過，`assembleDebug` 與 `assembleRelease` 均無錯誤建置成功。

---

## 一、狗狗縮圖精緻化成果 (Section A)

### 1. 狗狗原始資產確認與保留
- 完整保留既有 1024x1024 原始圖片資產（`dog_yellow_white_hero.png`、`dog_white_hero.png`、`dog_black_hero.png`、`dog_black_back_hero.png`、`dog_spotted_hero.png`、`dog_hero_happy.png`、`dog_drinking_water.png`、`dog_reminder_alarm.png` 等），無重新繪圖或替換。
- 未破壞已完成之 App Icon。

### 2. 角色光學比例與重心補償 (`DogVectorArtView.kt`)
不同耳型與身形的狗狗具有不同的透明邊界與視覺重心，統一設定單一 dp 會導致垂耳犬顯得偏小、立耳犬容易頂部裁切。本次實作角色級別光學補償：
- **垂耳犬 (`DogEarType.FLOPPY`，如小白/雲朵)**：
  - 視覺放大比例：`1.15f` (+15%)
  - 重心垂直校正：`-s * 0.032f`（向上微調，平衡下墜視覺）
- **半立耳/圓耳犬 (`DogEarType.SEMI_PRICK`, `DogEarType.ROUND`，如小黑/黑旋風)**：
  - 視覺放大比例：`1.13f` (+13%)
  - 重心垂直校正：`-s * 0.024f`
- **立耳犬 (`DogEarType.PRICK`，如大黃/旺財、花花、黑背將軍)**：
  - 視覺放大比例：`1.11f` (+11%)
  - 重心垂直校正：`-s * 0.016f`（保留頂部約 4% 邊距，確保高立耳不破版）

### 3. 統一縮圖容器元件 (`DogThumbnailStage`)
在 `DogVisualView.kt` 新增標準化 `DogThumbnailStage`：
- **容器規格**：圓形背景 (`CircleShape`)，柔和日系田園雙層徑向漸層 (`AppTheme.dogYellow.copy(alpha = 0.20f)` 至 `surfaceVariant.copy(alpha = 0.40f)`)。
- **內容比例**：主體尺寸佔比提升至約 88%，告別以往「圓圈大、狗狗小」的空曠感。
- **應用頁面**：
  - `DogsScreen` 當前夥伴卡片：`DogThumbnailStage(stageSize = 92.dp, dogSize = 82.dp)`
  - `DogsScreen` 106 隻狗狗圖鑑清單：`DogThumbnailStage(stageSize = 92.dp, dogSize = 82.dp)`
  - `DogDetailDialog` 詳情彈窗：主體由 `146.dp` 擴大至 `170.dp`（未解鎖輪廓線由 `124.dp` 擴大至 `148.dp`）
  - `StatisticsScreen` 田園成長橫幅：`DogThumbnailStage(stageSize = 82.dp, dogSize = 72.dp)`
  - `PremiumScreen` 頂部 Hero 狗狗：由 `96.dp` 調整為 `104.dp`，搭配 24dp 柔和圓角與暖金色柔光陰影

---

## 二、統計頁卡片與指標對齊成果 (Section B)

### 1. 導航磁貼對齊 (`QuickNavHub` & `QuickNavTile`)
- **欄寬均一**：使用 `Row` + 各 Tile `Modifier.weight(1f).fillMaxHeight()`，確保各欄完全等寬。
- **列高均一**：父層 `Row` 採用 `.height(IntrinsicSize.Max)` 動態計算同一列最高卡片高度，解決固定高度易爆版或高度參差不齊的問題。
- **圖示與基線對齊**：
  - 統一圖示尺寸為 `18.dp`，垂直居中置放。
  - 文字採用 `labelMedium` + `FontWeight.Bold`，搭配 `maxLines = 1` 與 `TextOverflow.Ellipsis`。
  - 實測在 Pixel 8 (1080x2400) 及字體放大環境下，`History`、`Challenges` 與 `Badges` 之垂直中心高度完全吻合（實測 `top=1207, bottom=1244`，誤差 0px）。

### 2. 關鍵指標卡片 (`KeyMetricsGrid` & `MetricCard`)
- 兩欄網格維持統一的 `horizontalArrangement = Arrangement.spacedBy(12.dp)` 與垂直 `12.dp` 間距。
- 卡片內部數值（`titleLarge`, `FontWeight.Black`）與單位（`bodySmall`）採用 `Alignment.Bottom` 搭配 `padding(bottom = 2.dp)` 基線對齊。

---

## 三、修改檔案清單

| 檔案路徑 | 類型 | 修改摘要 |
|---|---|---|
| `app/src/main/java/com/andy/fielddogwater/ui/components/DogVectorArtView.kt` | UI 元件 | 實作耳型與角色光學補償 (+11%～+15%) 及中心校正 |
| `app/src/main/java/com/andy/fielddogwater/ui/components/DogVisualView.kt` | UI 元件 | 新增標準化圓形漸層容器 `DogThumbnailStage` |
| `app/src/main/java/com/andy/fielddogwater/features/dogs/DogsScreen.kt` | 畫面 | 套用 `DogThumbnailStage` 於當前夥伴卡片與圖鑑清單 |
| `app/src/main/java/com/andy/fielddogwater/features/dogs/DogDetailDialog.kt` | 畫面 | 狗狗主體尺寸增加至 170dp（輪廓線增加至 148dp） |
| `app/src/main/java/com/andy/fielddogwater/features/statistics/StatisticsScreen.kt` | 畫面 | 田園伴侶套用 `DogThumbnailStage`，修復導航卡片等高與基線對齊 |
| `app/src/main/java/com/andy/fielddogwater/features/premium/PremiumScreen.kt` | 畫面 | 頂部 Hero 狗狗縮圖尺寸增至 104dp，圓角調為 24dp |

> [!NOTE]
> - iOS 原始碼完全未動。
> - Package ID (`com.andy.fielddogwater`)、AdMob 廣告單元 ID、Play Billing 產品 ID 未做任何變更。
> - 未執行任何 `git commit` 或 `git push`。

---

## 四、測試與建置驗證結果

### 1. 單元測試 (Unit Tests)
- **指令**: `./gradlew testDebugUnitTest`
- **結果**: **BUILD SUCCESSFUL**
- **詳細統計**:
  - 總測試數: **313**
  - 失敗 (Failures): **0**
  - 錯誤 (Errors): **0**
  - 跳過 (Skipped): **0**

### 2. Debug 建置 (assembleDebug)
- **指令**: `./gradlew assembleDebug`
- **結果**: **BUILD SUCCESSFUL** (產出 `app-debug.apk`)

### 3. Release 釋出建置 (assembleRelease)
- **指令**: `./gradlew assembleRelease`
- **結果**: **BUILD SUCCESSFUL** (R8 混淆、Proguard、資源優化與 APK 打包全數通過)

### 4. 業務邏輯確認
- AdMob 橫幅廣告與獎勵廣告邏輯保持原狀。
- UMP 隱私同意架構未受影響。
- Google Play In-App Billing (PRO 永久買斷及年訂閱) 邏輯無變更。
- 15 分鐘打卡冷卻規則保持不變。

---

## 五、實機截圖比對清單

截圖已儲存於 `Android/screenshots/` 目錄：

| 項次 | 項目 | 修改前 (Before) | 修改後 (After) |
|---|---|---|---|
| 1 | 首頁狗狗縮圖 | `screenshots/before/before_01_home.png` | `screenshots/after/after_01_home.png` |
| 2 | 狗狗圖鑑清單 | `screenshots/before/before_02_dogs.png` | `screenshots/after/after_02_dogs.png` |
| 3 | 狗狗詳情彈窗 | `screenshots/before/before_03_dog_detail.png` | `screenshots/after/after_03_dog_detail.png` |
| 4 | 統計頁完整畫面 | `screenshots/before/before_04_statistics.png` | `screenshots/after/after_04_statistics.png` |
| 5 | 歷史紀錄與挑戰卡片局部 | `screenshots/before/before_05_stats_cards_crop.png` | `screenshots/after/after_05_stats_cards_crop.png` |
| 6 | Premium 買斷頁面 | `screenshots/before/before_06_premium.png` | `screenshots/after/after_06_premium.png` |
