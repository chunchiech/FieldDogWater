# FieldDogWater Android — Version 1.0.5 (Build 8) Release Upgrade 報告

> **發布目標**：因應 Google Play Console 已佔用 versionCode 7，安全升級至 versionCode 8 (1.0.5)  
> **套件識別碼 (Package ID)**：`com.andy.fielddogwater`  
> **更新版本**：`versionName = 1.0.5`，`versionCode = 8`  
> **發布狀態**：正式 Release AAB 已簽署並驗證完成，**等待使用者最終確認**  

---

## 一、版本修改前後比較 (Version Diff)

| 設定項目 | 修改前 (Baseline) | 修改後 (Target) | 狀態 |
|---|---|---|:---:|
| **Package ID** | `com.andy.fielddogwater` | `com.andy.fielddogwater` | **一致** |
| **versionCode** | `7` | `8` | **升級完成** |
| **versionName** | `1.0.4` | `1.0.5` | **升級完成** |
| **修改檔案** | `Android/app/build.gradle.kts` | `Android/app/build.gradle.kts` | **已修改** |
| **設定備份** | — | `Android/app/build.gradle.kts.version_1.0.4_code7.bak` | **已備份** |

### 程式碼變更 (Git Diff)
```diff
diff --git a/Android/app/build.gradle.kts b/Android/app/build.gradle.kts
index faf47c2..ee85ecc 100644
--- a/Android/app/build.gradle.kts
+++ b/Android/app/build.gradle.kts
@@ -12,8 +12,8 @@ android {
         applicationId = "com.andy.fielddogwater"
         minSdk = 24
         targetSdk = 36
-        versionCode = 7
-        versionName = "1.0.4"
+        versionCode = 8
+        versionName = "1.0.5"
 
         testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"
```

---

## 二、正式 Release AAB 產出與完整性校驗

| 檢驗項目 | 規範標準 | 實際檢驗結果 | 狀態 |
|---|---|---|:---:|
| **AAB 完整路徑** | 預設 Bundle 路徑 | `/Users/andy/FieldDogWater/Android/app/build/outputs/bundle/release/app-release.aab` | **MATCH** |
| **AAB 檔案大小** | 正式發布 Bundle | `26,698,782 bytes` (~25.46 MB) | **MATCH** |
| **SHA-256 雜湊值** | 實體驗證 | `9120a3a967145d60d19abdcb9cd371648c1dc45471e0b400f0f6f57d64f9690b` | **VERIFIED** |
| **Package ID** | `com.andy.fielddogwater` | `com.andy.fielddogwater` (AAB Manifest 與 BuildConfig 雙重核驗) | **MATCH** |
| **versionCode** | `8` | `8` (AAB Manifest 與 BuildConfig 雙重核驗) | **MATCH** |
| **versionName** | `1.0.5` | `1.0.5` (AAB Manifest 與 BuildConfig 雙重核驗) | **MATCH** |
| **簽署金鑰庫** | `fielddogwater-upload.jks` | `/Users/andy/.android/fielddogwater-upload.jks` (alias: `fielddogwater-upload`) | **MATCH** |
| **簽署憑證主體** | 正式金鑰 | `CN=FieldDogWater, OU=FieldDogWater, O=FieldDogWater, C=TW` (有效至 2054 年) | **VALID** |
| **憑證 SHA-256 指紋** | 正式金鑰指紋 | `AE:AE:11:0B:BF:2C:77:06:53:5A:BD:F3:08:41:80:60:77:17:B8:D5:E9:05:AD:2A:BD:12:94:CE:CF:B7:CD:58` | **VALID** |
| **jarsigner 驗證** | 簽章完整性 | `jar verified.`（通過） | **PASSED** |
| **R8 映射檔** | 符號對應檔備份 | `Android/app/build/outputs/mapping/release/mapping.txt`<br>封裝備份：`mapping-1.0.5-8-final.txt.gz` | **READY** |

---

## 三、建置與回歸測試結果

### 1. 單元測試 (Unit Tests)
- **指令**：`./gradlew testDebugUnitTest`
- **結果**：**313 / 313 項測試全部通過 (100% SUCCESS, 0 Failures)**
- **重點涵蓋**：
  - 狗狗互動狀態機（點擊撒嬌、搖尾巴、飲水互動、自然休眠）
  - 大黃 40 句專屬雙語語音資產解析架構與播放器
  - Google Play 年費方案無試用防回歸測試（`AnnualSubscriptionNoTrialTest`）
  - 商品 ID 與 Pro 買斷權限完整性（`BillingProductIdIntegrityTest`、`BillingProEntitlementRegressionTest`）
  - 核心水量演算法與 Room 遷移

### 2. Release 編譯
- **`assembleRelease`**：**BUILD SUCCESSFUL in 1m 11s**（49 actionable tasks，通過 LintVital 及 R8 混淆）。
- **`bundleRelease`**：**BUILD SUCCESSFUL in 4s**（產出正式簽署 `app-release.aab`）。

---

## 四、關鍵環境與安全隔離校驗

| 檢驗項目 | 目標規格 | 實際驗證結果 | 狀態 |
|---|---|---|:---:|
| **AdMob 環境旗標** | `IS_PRODUCTION_ADS = true` | `BuildConfig.IS_PRODUCTION_ADS = true` | **PROD** |
| **正式 AdMob App ID** | `ca-app-pub-9011851536297498~6506657348` | 已寫入 Merged Manifest 與 BuildConfig | **MATCH** |
| **正式 Rewarded Ad ID** | `ca-app-pub-9011851536297498/9325051515` | 已寫入 BuildConfig | **MATCH** |
| **Debug 測試廣告 ID** | 嚴禁混入 Release | 全域檢索 `ca-app-pub-3940256099942544` 為 **0 次出現** | **CLEAN** |
| **Billing 商品配置** | 年費 NT$390 / 終身 NT$490 | `com.chunchieh.fielddogwater.annual` 與 `lifetime` 保持不變 | **MATCH** |
| **iOS 2.0 專案隔離** | 100% 唯讀凍結 | `iOS/` 目錄時間未變，`git diff iOS/` 零變更 | **CLEAN** |

---

## 五、發布交付物路徑

1. **正式 Release AAB**：
   ```text
   /Users/andy/FieldDogWater/Android/app/build/outputs/bundle/release/app-release.aab
   ```
2. **R8 反混淆映射檔**：
   ```text
   /Users/andy/FieldDogWater/Android/app/build/outputs/mapping/release/mapping.txt
   ```
3. **映射檔壓縮備份**：
   ```text
   /Users/andy/FieldDogWater/Android/app/build/outputs/mapping/release/mapping-1.0.5-8-final.txt.gz
   ```

---

## 六、遵守禁止事項聲明

- [x] **未執行** Git commit。
- [x] **未執行** Git push。
- [x] **未上傳** Google Play Console。
- [x] **未提交** 正式發布。
- [x] **未修改** 任何業務功能或程式碼邏輯（僅純升級 versionCode 與 versionName）。
- [x] 作業已完成並停止，等待使用者確認下一步。
