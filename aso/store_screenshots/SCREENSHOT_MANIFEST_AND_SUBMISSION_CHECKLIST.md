# FieldDogWater 商店截圖清單、手動提交檢核表與排名追蹤說明

> 規格：Apple 6.9" iPhone 官方直式規格 **`1320 × 2868` PNG（RGB，無 Alpha 通道）**，亦相容 Google Play 手機直式截圖。

---

## 1. 正式商店截圖清單（共 10 張）

### 繁體中文（`zh-Hant` — 台灣 App Store / Google Play）
| 順序 | 檔案路徑 | 尺寸 | 展示主題與用途 |
|---|---|---|---|
| 1 | `zh-Hant/01_zh_home.png` | `1320×2868` PNG | 大黃陪你，每天喝出好習慣（首頁飲水進度圓環） |
| 2 | `zh-Hant/02_zh_dogs.png` | `1320×2868` PNG | 收藏 57 隻台灣本土田園犬（狗狗圖鑑差異化賣點） |
| 3 | `zh-Hant/03_zh_drinks.png` | `1320×2868` PNG | 120 款飲品補水係數精準算（飲品紀錄與目標） |
| 4 | `zh-Hant/04_zh_fields.png` | `1320×2868` PNG | 喝水灌溉 21 個四季田園（成長與收集動機） |
| 5 | `zh-Hant/05_zh_stats.png` | `1320×2868` PNG | 月曆補打卡、趨勢統計免註冊（習慣留存與本機隱私） |

### 英文（`en-US` — 美國與國際 App Store / Google Play）
| 順序 | 檔案路徑 | 尺寸 | 展示主題與用途 |
|---|---|---|---|
| 1 | `en-US/01_en_home.png` | `1320×2868` PNG | Build a Daily Hydration Habit |
| 2 | `en-US/02_en_dogs.png` | `1320×2868` PNG | Collect 57 Cute Countryside Dogs |
| 3 | `en-US/03_en_drinks.png` | `1320×2868` PNG | 120+ Drinks & Hydration Ratios |
| 4 | `en-US/04_en_fields.png` | `1320×2868` PNG | Unlock 21 Seasonal Fields |
| 5 | `en-US/05_en_stats.png` | `1320×2868` PNG | Streaks, Calendar & Privacy First |

---

## 2. App Store Connect 待提交對照清單（嚴格對照主方案）

1. **登入** `https://appstoreconnect.apple.com/apps/6804364875`
2. **立即更新（免建新版本）**：
   - `zh-Hant` Promotional Text（89/170 字）貼上主方案版本並儲存。
   - `en-US` Promotional Text（144/170 字）貼上主方案版本並儲存。
   - Support URL：`https://chunchiech.github.io/FieldDogWater/support/`
   - Marketing URL：`https://chunchiech.github.io/FieldDogWater/`
   - Privacy Policy URL：`https://chunchiech.github.io/FieldDogWater/privacy.html`
3. **隨下次版本更新時提交**：
   - `zh-Hant`：Subtitle（16/30 字）、Keywords（58/100 字元，零重複）＋上傳 `zh-Hant/01~05.png`。
   - `en-US`：Subtitle（29/30 chars）、Keywords（94/100 chars，零重複）＋上傳 `en-US/01~05.png`。
4. **提交後驗證**：於 App Store 商品頁確認兩語系皆顯示 5 張新截圖，點擊 Support / Privacy 連結均回傳 HTTP 200。

---

## 3. Google Play Console 待提交對照清單

1. **登入 Google Play Console → `com.andy.fielddogwater` → 主要商店資訊**：
   - 繁體中文名稱：`FieldDogWater 田園犬喝水提醒・飲水紀錄`（≤30 字）
   - 簡短說明（64/80 字）貼上主方案版本。
   - 上傳 `zh-Hant/01~05.png` 與 `en-US/01~05.png`。
   - 網站：`https://chunchiech.github.io/FieldDogWater/`
   - 隱私權政策：`https://chunchiech.github.io/FieldDogWater/privacy.html`
   - 支援信箱：`chunchiech@gmail.com`

---

## 4. `track_aso_rankings.py` 排名定義與資料限制說明

- **資料來源**：Apple 官方公開 `itunes.apple.com/search` 與 `itunes.apple.com/lookup` API（免費、無須私有金鑰）。
- **搜尋結果上限**：每次查詢 `limit=50`，若未在前 50 名內則記為 `>50`。
- **API 位置 vs. 官方實際搜尋排名**：iTunes Search API 回傳的是無個人化之公開檢索排序，與 iPhone App Store 實際裝置搜尋結果（受裝置語系、地區、個人化與 Apple Search Ads 影響）可能存在 ±1–5 名誤差，適合作為長期週期趨勢追蹤基準。
