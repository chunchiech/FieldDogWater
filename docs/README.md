# FieldDogWater - 官方支援、隱私權政策與服務條款網站 (Official Support & Legal Portal)

本專案為 **FieldDogWater（田野犬喝水）** iOS 應用程式專屬之官方支援網站、隱私權政策及服務條款（Terms / EULA）頁面，採用「繁體中文（zh-Hant）+ English」全站雙語架構，專為 **Apple App Store Connect** 審查與全球使用者服務而設計。

---

## 🔗 App Store Connect 填寫網址清單 (App Store Connect URLs)

在 App Store Connect 的 App 資訊與發布頁面中，請直接填寫以下網址：

| 項目 (Field) | 繁體中文 / 全球通用 URL | 說明 |
| :--- | :--- | :--- |
| **支援網址 (Support URL)** | `https://chunchiech.github.io/FieldDogWater-Support/` | 首頁兼具產品功能、FAQ、疑難排解與支援信箱 |
| **專屬技術支援網址 (Dedicated Support URL)** | `https://chunchiech.github.io/FieldDogWater-Support/support.html` | 專屬客戶服務與常見故障排除指南頁面 |
| **隱私權政策網址 (Privacy Policy URL)** | `https://chunchiech.github.io/FieldDogWater-Support/privacy.html` | 完整符合 Apple 規範之本機優先隱私政策 |
| **服務條款與授權合約 (Terms / EULA URL)** | `https://chunchiech.github.io/FieldDogWater-Support/terms.html` | 內購訂閱規範、健康免責聲明與授權合約 |
| **行銷網址 (Marketing URL - 選填)** | `https://chunchiech.github.io/FieldDogWater-Support/` | 官方產品功能與品牌介紹首頁 |

> 💡 **小提示**：所有頁面均支援自動語系偵測、網址參數切換（例：`?lang=en` 或 `?lang=zh-Hant`），並提供導覽列即時切換按鈕。

---

## 📁 專案檔案架構 (File Structure)

```text
FieldDogWater-Support/
├── index.html       # 官方首頁：產品功能介紹、常見問題 (FAQ)、技術支援管道（雙語）
├── privacy.html     # 官方隱私權政策：符合 Apple 審查之純本機 SwiftData 隱私宣告（雙語）
├── terms.html       # 服務條款與 EULA：內購訂閱、健康免責聲明與授權協議（雙語）
├── support.html     # 專屬客戶支援與排查指南頁面（雙語）
├── styles.css       # 專屬樣式表：Apple 原生質感、水藍與田園綠調、全螢幕響應式設計 (RWD)
├── main.js          # 前端雙語切換邏輯與 localStorage 偏好記憶腳本
├── .nojekyll        # 告知 GitHub Pages 跳過 Jekyll 轉換，確保所有靜態資源正常載入
└── README.md        # 專案說明與部署指南
```

---

## 🚀 GitHub Pages 部署與更新

### 儲存庫資訊
- **GitHub Repository**: `https://github.com/chunchiech/FieldDogWater-Support`
- **GitHub Pages Live URL**: `https://chunchiech.github.io/FieldDogWater-Support/`
- **Default Branch**: `main`

### 本機預覽方式
在終端機中進入資料夾並啟動本地 HTTP 伺服器：
```bash
cd /Users/andy/FieldDogWater/FieldDogWater/FieldDogWater-Support
python3 -m http.server 8080
```
於瀏覽器開啟：`http://localhost:8080`

---

## 🛡️ 官方聯絡資訊
- **開發者支援信箱**：`chunchiech@gmail.com`
