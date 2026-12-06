---
keywords: [databaseProvider, currentRecordIdProvider, computeShortcuts, iconHeightFor, pageProvider, AppPage]
updated: 2026-12-06
---

# 狀態與頁面導覽

App 以 Riverpod 管理狀態：資料庫的 `Stream` 包成 providers，畫面以 `ref.watch` 取得即時資料。頁面切換不使用路由堆疊，而是由 `pageProvider` 在主殼層切換。

## 職責

- 負責：啟動時注入資料庫與圖片儲存、目前開啟的紀錄、快捷列內容的計算、圖標顯示高度的換算、頁面切換。
- 不負責：資料的持久化（見 [資料模型與資料庫](data-model.md)）。

## 組成

| 單元 | 角色 |
|---|---|
| `databaseProvider`、`imageStoreProvider`、`initialRecordIdProvider` | 預設拋出 `UnimplementedError`，必須在 `main()`（與測試）以 override 注入 |
| `currentRecordIdProvider` | 目前開啟的紀錄 id；`open` 會同時更新該紀錄的 `lastOpenedAt` |
| `settingsProvider`、`iconStylesProvider`、`styleUsageProvider` | 直接包裝資料庫的 watch 串流 |
| `recordProvider`、`recordImagesProvider`、`placedIconsProvider` | 依 id 參數化（family）的紀錄、圖片、放置圖標串流 |
| `shortcutStylesProvider` | 以 `computeShortcuts` 算出快捷列的「常用」與「最近」 |
| `pageProvider` | 目前頁面，值為 `AppPage`：`main`、`records`、`restaurants`、`icons`、`settings` |

## 運作流程

### 啟動

1. `main()` 建立 `AppDatabase`（資料庫名稱 `order_tag`）與 `ImageStore`。
2. 以 `mostRecentlyOpenedRecordId` 取得上次開啟的紀錄 id，作為 `initialRecordIdProvider` 的值，使 App 開啟後回到該紀錄；沒有紀錄時主畫面顯示「新增」按鈕。

### 快捷列計算

`computeShortcuts` 先排除 `hidden` 的樣式，再分兩組：

- 常用：`pinned` 為真者，依 `pinOrder` 遞增。
- 最近：未釘選且 `lastUsedAt` 不為空者，依 `lastUsedAt` 遞減，取前 `recentCount` 個（設定頁可選 3–10）。

### 圖標大小

`iconHeightFor` 以 `iconBaseHeight`（28dp）乘上 `sizeOverride`；沒有個別覆寫時乘上全域 `globalScale`。縮放範圍由 `minIconScale`（0.5）與 `maxIconScale`（2.0）界定。

### 頁面切換

- 側邊抽屜的項目呼叫 `PageNotifier.go` 切換 `AppPage`。
- 非主頁面以 `PopScope` 攔截系統返回，改為回到 `AppPage.main`。
- 「新增」（`startNewRecord`）選擇來源（拍照、相簿、常用餐廳）後建立紀錄、設為目前紀錄並回到主畫面。從常用餐廳新增時，紀錄名稱為 `餐廳名 YYYY/MM/DD`；其他來源為 `YYYY-MM-DD HH:mm`。

## 對外契約

被所有畫面使用；本身依賴 `AppDatabase` 與 `ImageStore`。

## 限制與取捨

- 刪除目前開啟的紀錄後，`currentRecordIdProvider` 改為最近開啟的另一筆；沒有其他紀錄時為空。
- 設定頁的「刪除前再確認」固定開啟，沒有可切換的開關。
