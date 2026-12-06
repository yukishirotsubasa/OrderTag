---
keywords: [workflow_dispatch, github-pages, BASE_PATH, npm ci, upload-pages-artifact, deploy-pages]
updated: 2026-12-06
---

# 網頁版部署到 GitHub Pages

網頁版由名為 `Deploy web prototype to GitHub Pages` 的 GitHub Actions workflow 建置並發佈成靜態網站。涵蓋觸發條件、建置內容與第一次啟用的設定。

## 設定項

| 名稱 | 必填 | 預設值 | 說明 |
|---|---|---|---|
| `BASE_PATH` | 否 | `./` | Vite 的 `base`。預設相對路徑，所以不需要知道 repository 名稱 |
| 觸發分支 | — | `master`、`main` | 推送到這兩個分支且變動了網頁版專案或 workflow 本身時觸發 |
| `workflow_dispatch` | — | 啟用 | 可在 Actions 頁手動執行 |
| Node.js | — | `22` | workflow 使用的版本，需滿足 Vite 8 的要求 |
| 權限 | — | `contents: read`、`pages: write`、`id-token: write` | 部署所需的最小權限 |
| `concurrency` | — | 群組 `pages`，不取消進行中的部署 | 同時只進行一個部署 |

## 操作步驟

1. 把 repository 推到 GitHub。預期：Actions 頁看得到 `Deploy web prototype to GitHub Pages`。
2. 在 repository 的 Settings → Pages，把 Source 設為 **GitHub Actions**。預期：Pages 設定顯示由 workflow 部署。
3. 推送到 `master` 或 `main`，或在 Actions 頁手動執行 workflow。預期：`build` 與 `deploy` 兩個 job 依序成功。
4. 開啟 `deploy` job 輸出的頁面網址，網址的子路徑為 `/<repo>/`。預期：看到「點餐小幫手」與「新增」按鈕。

### workflow 內容

1. `build` job：以 `npm ci` 安裝（使用 lockfile），執行 `npm run build`（型別檢查加 Vite 建置），以 `configure-pages` 取得設定，將建置輸出以 `upload-pages-artifact` 上傳。
2. `deploy` job：依賴 `build`，環境為 `github-pages`，以 `deploy-pages` 發佈。

## 驗證與觀測

- Actions 頁兩個 job 皆為綠色。
- 開啟頁面後瀏覽器的開發者工具沒有 404：資源路徑為相對路徑，若出現 404 代表 `BASE_PATH` 被設成與實際子路徑不符的值。
- 手機實測項目與開啟方式見 [如何在本機執行與建置網頁版](../guides/web-local-development.md)。

## 故障排除

| 徵狀 | 可能原因 | 處理 |
|---|---|---|
| `deploy` job 失敗並提示找不到 Pages 設定 | Pages 的 Source 尚未設為 GitHub Actions | 依步驟 2 設定後重新執行 |
| 推送後沒有觸發 | 變動的檔案不在網頁版專案內，或推送的分支不是 `master`／`main` | 手動執行 workflow，或確認分支與變動的檔案 |
| `npm ci` 失敗 | lockfile 與 `package.json` 不一致 | 在本機重新 `npm install` 並提交 lockfile |
| 建置步驟型別檢查失敗 | TypeScript 錯誤 | 在本機執行 `npm run build` 重現並修正 |
| 頁面空白、資源 404 | `BASE_PATH` 與實際子路徑不符 | 不設定 `BASE_PATH`，使用預設的 `./` |
