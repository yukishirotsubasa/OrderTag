# 點餐小幫手 · 網頁原型

Android 版的網頁輕量版：拍下或選取菜單照片，在照片上釘圖標標示要點的餐點。
原生網頁技術（TypeScript + Vite，無框架），build 後約 18 KB（gzip）。

## 與 Android 版的差異

| 項目 | 網頁版 |
|---|---|
| 點餐紀錄、圖片、已放置圖標 | 只存在記憶體，關閉或重載分頁即消失 |
| 圖標庫（文字／Emoji）與設定 | 存在瀏覽器 `localStorage` |
| 圖片圖標 | 不支援 |
| 常用餐廳 | 不支援 |
| 存到相簿 | 無法使用，改為「分享」（Web Share）或「下載圖片」 |
| 震動回饋 | 僅 Android 瀏覽器有效 |
| 權限被拒的「前往設定」 | 無法使用 |

## 開發

需要 Node.js 20.19+（Vite 8）。

```powershell
npm install
npm run dev        # http://localhost:5173
npm run build      # 型別檢查 + 產出 dist/
npm run preview
```

`vite.config.ts` 的 `base` 預設為 `./`（相對路徑），所以 `dist/` 放到任何子路徑
（例如 GitHub Pages 的 `https://<user>.github.io/<repo>/`）都能運作；
需要絕對路徑時設環境變數 `BASE_PATH`。

## 部署

推送到 `master` / `main` 且變動 `webapp/**` 時，
[`.github/workflows/deploy-web.yml`](../.github/workflows/deploy-web.yml) 會建置並發佈到 GitHub Pages
（也可在 Actions 頁手動執行）。首次使用需在 repo 的 Settings → Pages 把 Source 設為 **GitHub Actions**。

## 結構

| 檔案 | 對應 Android |
|---|---|
| `src/logic.ts` | `providers.dart`（快捷列、圖標大小）、命名規則 |
| `src/store.ts` | `database.dart`（連動刪除、歷史圖標規則；記憶體 + localStorage） |
| `src/sticker.ts` | `sticker.dart`（畫面與匯出共用同一份繪製） |
| `src/stage.ts` | `image_canvas.dart`（縮放平移、圖標命中與拖曳，Pointer Events） |
| `src/picker.ts` | `image_import.dart`（相簿多選、拍照連拍、縮到 2048px） |
| `src/exporter.ts` | `exporter.dart`（合成 PNG；分享／下載） |
| `src/pages/*` | 各畫面 |

## 已知限制

- 瀏覽器的返回鍵會先離開目前模式（放置／移動／輪播），其餘頁面以 hash 路由切換；側選單切頁不疊歷史，任一頁按返回一步回主畫面。
- 輪播不支援首尾循環。
- 編輯圖標時按瀏覽器返回會直接捨棄修改（不跳「放棄修改？」）。
- 取消拍照／選檔依賴 `<input>` 的 `cancel` 事件，舊版瀏覽器可能不會回報。
- 尚未在真機（iOS Safari、Android Chrome）實測觸控手勢、相機與 Web Share。
