# FieldDogWater Android — Production Release Gate 檢查報告

> **專案名稱**：FieldDogWater（田園犬喝水提醒）  
> **發布目標**：Google Play Production Release Gate 最終審核  
> **基準版本**：`versionName = 1.0.4`，`versionCode = 7`  
> **套件識別碼 (Package ID)**：`com.andy.fielddogwater`  
> **發布狀態**：已產出正式簽署 Release AAB，各項指標皆通過驗收，**等待使用者最終確認授權**  

---

## 一、Release AAB 產出與完整性校驗

| 檢驗項目 | 規範標準 | 實際值 / 檢驗結果 | 狀態 |
|---|---|---|:---:|
| **AAB 輸出路徑** | Release Bundle 預設路徑 | `/Users/andy/FieldDogWater/Android/app/build/outputs/bundle/release/app-release.aab` | **MATCH** |
| **AAB 檔案大小** | 正式 Release Bundle | `26,698,786 bytes` (~25.46 MB) | **MATCH** |
| **SHA-256 雜湊值** | 實體驗證 | `2823a8b8cad5ba52682dc03a4256fbbadc40dad0ec293c3227bb6bb30e49a5ec` | **VERIFIED** |
| **Package ID** | `com.andy.fielddogwater` | `com.andy.fielddogwater` | **MATCH** |
| **versionName** | `1.0.4` | `1.0.4` | **MATCH** |
| **versionCode** | `7` | `7` | **MATCH** |
| **簽署金鑰庫** | `fielddogwater-upload.jks` | `/Users/andy/.android/fielddogwater-upload.jks` (alias: `fielddogwater-upload`) | **MATCH** |
| **憑證 SHA-256 指紋** | 正式上傳憑證 | `AE:AE:11:0B:BF:2C:77:06:53:5A:BD:F3:08:41:80:60:77:17:B8:D5:E9:05:AD:2A:BD:12:94:CE:CF:B7:CD:58` | **VALID** |
| **憑證有效期** | 長期有效 | 至 2054 年 | **VALID** |
| **R8 Mapping 檔** | 混淆對應表備份 | `Android/app/build/outputs/mapping/release/mapping.txt` (73,762,583 bytes)<br>封裝備份：`mapping-1.0.4-7.txt.gz` (5,237,068 bytes) | **READY** |

---

## 二、Google Play versionCode 規則重要說明與建議

依據本次保護條件規範：**「若 Google Play 要求更高 versionCode，先提出原因與建議，不要自行修改」**：

1. **現狀說明**：
   - 本次產出嚴格遵照指令設定為 **`versionCode = 7` / `versionName = 1.0.4`**。
   - 先前在開發與測試軌道（如 Google Play Console Internal / Closed Testing 或先前審查版本）中，若 Google Play Console 已經上傳或記錄過 `versionCode = 7`，當再次上傳相同 `versionCode 7` 時，Google Play 會出現以下限制阻擋：
     > *「版本代碼 7 已由其他版本使用，請使用其他版本代碼。」(Version code 7 has already been used. Try another version code.)*

2. **專家建議**：
   - **情況 A（若 Console 尚未上傳過 versionCode 7）**：可直接上傳本次產出的 `versionCode 7` AAB。
   - **情況 B（若 Console 提示版本代碼衝突）**：建議將版本號提升至：
     - `versionCode = 8`
     - `versionName = "1.0.5"`
     （目前程式碼隨時可在獲得您的指令後，以 1 分鐘內快速重編出對應的 `versionCode 8` Release AAB）。

---

## 三、關鍵功能與環境全面驗證結果

### 1. 單元測試與回歸測試 (Unit Tests)
- **執行指令**：`./gradlew testDebugUnitTest`
- **測試結果**：**313 / 313 項測試全部通過 (100% SUCCESS, 0 Failures)**
- **涵蓋範圍**：
  - 狗狗互動狀態機（`DogInteractionStateParityTest`、`DogInteractionManagerParityTest`、`HomeDogInteractionIntegrationTest`）
  - 語音資產與多語言切換（`DogVoiceAssetArchitectureTest`、`DogVoiceLinesTest`、`DogVoiceResolverTest`）
  - 訂閱防回歸（`AnnualSubscriptionNoTrialTest`、`BillingProductIdIntegrityTest`、`BillingProEntitlementRegressionTest`）
  - 水量演算法與 Room 遷移（`HydrationSettlementPipelineAuditTest`、`RoomMigrationTest`）

### 2. Google Play Billing 商品與訂閱配置
- **年費訂閱 (Annual Subscription)**：
  - Product ID：`com.chunchieh.fielddogwater.annual`
  - 定價：NT$390 / 年
  - **免費試用**：已確認移除 3 天免費試用 Offer，改為直接付費 Base Plan。
- **終身買斷 (Lifetime IAP)**：
  - Product ID：`com.chunchieh.fielddogwater.lifetime`
  - 定價：NT$490 一次性買斷
- **Premium 權限驗證**：
  - 驗證 `isPremiumActive` / `BillingRepository.isProUnlocked` 正確解鎖所有狗狗、自訂飲品、雙語語音夥伴設定及完全無廣告特權。

### 3. AdMob / UMP 正式環境隔離校驗
- **正式 App ID**：`ca-app-pub-9011851536297498~6506657348`
- **正式激勵廣告單元 ID**：`ca-app-pub-9011851536297498/9325051515`
- **正式環境旗標**：`BuildConfig.IS_PRODUCTION_ADS = true`
- **測試廣告 ID 隔離**：確認 Release AAB 及 Merged Manifest 中 **零測試廣告 ID 殘留**（Debug 測試 ID `ca-app-pub-3940256099942544~3347511713` 僅於 Debug build 生效）。
- **UMP 隱私同意規範**：正式啟用 Google User Messaging Platform 於進入點檢查，符合歐盟與 Google Play 隱私合規政策。

### 4. iOS 2.0 專案零修改保護
- **檢查指令**：`git status --porcelain iOS/`
- **檢查結果**：**完全乾淨無變更**，iOS 原始碼與正式資產 100% 唯讀凍結。

---

## 四、發布交付物路徑一覽

1. **正式 Release AAB**：
   ```text
   /Users/andy/FieldDogWater/Android/app/build/outputs/bundle/release/app-release.aab
   ```
2. **R8 符號與反混淆映射檔**：
   ```text
   /Users/andy/FieldDogWater/Android/app/build/outputs/mapping/release/mapping.txt
   ```
3. **映射檔壓縮備份**：
   ```text
   /Users/andy/FieldDogWater/Android/app/build/outputs/mapping/release/mapping-1.0.4-7.txt.gz
   ```

---

## 五、後續發布動作等待確認

依據保護條件，未獲得使用者進一步指示前：
- **不執行** Git commit 或 Git push。
- **不自動發布** 至 Google Play Console。
- 本報告已就緒，請檢閱上方成果與 `versionCode 7` 建議；當您確認後，即可進行 Google Play 正式發布操作。
