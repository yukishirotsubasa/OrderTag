---
keywords: [npm install, npm run dev, npm run build, npm run preview, BASE_PATH]
updated: 2026-12-06
---

# 如何在本機執行與建置網頁版

從安裝相依到在瀏覽器與手機上開啟網頁版，以及產出可部署的靜態檔案。網頁版是獨立的專案，不需要 Flutter。

## 前置條件

- Node.js 20.19 以上，或 22.12 以上（Vite 8 的需求）。
- 現代瀏覽器；手機實測需要 Android Chrome 或 iOS Safari。

## 步驟

1. 在網頁版專案目錄安裝相依。預期：`npm install` 成功結束。

```powershell
npm install
```

2. 啟動開發伺服器。預期：終端機顯示本機網址（預設 `localhost:5173`），瀏覽器開啟後看到「點餐小幫手」與「新增」按鈕；修改程式後頁面自動更新。

```powershell
npm run dev
```

3. 建置。預期：先通過型別檢查，再於 `dist` 產出靜態檔案；沒有錯誤輸出。

```powershell
npm run build
```

4. 以建置結果預覽。預期：開啟的內容與部署後相同。

```powershell
npm run preview
```

### 在手機上開啟開發版

| 方式 | 做法 | 能測的範圍 |
|---|---|---|
| 同一個 Wi-Fi | `npm run dev -- --host`，手機開 `<電腦 IP>:5173`（http） | 除分享外的功能；`http` 不是安全環境，沒有 `navigator.share`，匯出只會出現「下載圖片」 |
| USB 轉發（Android） | `adb reverse tcp:5173 tcp:5173`，手機 Chrome 開 `localhost:5173` | 全部，`localhost` 視為安全環境 |
| 已部署的頁面 | 見 [網頁版部署到 GitHub Pages](../operations/web-deploy.md) | 全部 |

### 部署到子路徑

`BASE_PATH` 預設為 `./`（相對路徑），建置結果放在任何子路徑都能運作。需要絕對路徑時在建置前設定環境變數：

```powershell
$env:BASE_PATH = '/order-tag/'; npm run build
```

## 驗證

- `npm run build` 無錯誤。
- 手動流程：新增 → 相簿選一張圖 → 點快捷列圖標再點圖片放置 → 點該圖標進入移動模式 → ⋮ → 分享／下載圖片，下載的 PNG 含圖標。

## 常見問題

- 啟動時出現 `Vite requires Node.js version 20.19+ or 22.12+`：Node.js 版本過舊，升級後重試。
- 手機上沒有「分享…」選項：頁面不是 HTTPS 也不是 `localhost`，或瀏覽器不支援分享檔案；改用上表的 USB 轉發或部署後的網址。
