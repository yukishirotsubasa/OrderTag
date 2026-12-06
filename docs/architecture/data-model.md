---
keywords: [AppDatabase, IconStyles, PlacedIcons, cleanupHiddenStyles, removeStyle, saveRestaurant]
updated: 2026-12-06
---

# 資料模型與資料庫

點餐紀錄、圖標、常用餐廳與設定全部存在本機 SQLite，由 drift 的 `AppDatabase` 管理。資料庫只記錄圖片檔名，圖片檔本身由 `ImageStore` 保管（見 [圖片儲存](image-storage.md)）。

## 職責

- 負責：資料表結構、外鍵連動刪除、圖標樣式的隱藏／刪除規則、各列表畫面用的彙總查詢。
- 不負責：實際刪除圖片檔。刪除類方法只回傳「不再被使用的檔名」，由呼叫端交給 `ImageStore.deleteAll`。

## 組成

| 資料表 | 用途 | 重點欄位 |
|---|---|---|
| `OrderRecords` | 點餐紀錄 | `name`, `createdAt`, `lastOpenedAt` |
| `RecordImages` | 紀錄內的菜單圖片 | `recordId`, `fileName`, `width`, `height`, `sortOrder` |
| `IconStyles` | 圖標樣式庫 | `type`（`IconType`：`text`／`emoji`／`image`）, `content`, `sizeOverride`, `pinned`, `pinOrder`, `hidden`, `lastUsedAt` |
| `PlacedIcons` | 放在圖片上的圖標 | `imageId`, `styleId`, `x`, `y`（0..1 的正規化中心座標） |
| `Restaurants` | 常用餐廳 | `name`, `sortOrder` |
| `RestaurantImages` | 餐廳的菜單圖片 | 同 `RecordImages`，外鍵為 `restaurantId` |
| `AppSettings` | 全域設定，固定單列 `id = 1` | `globalScale`（預設 `1.0`）, `recentCount`（預設 `5`） |

數字圖標沒有獨立的 `IconType`：內容全為數字的 `text` 樣式在繪製時使用較窄的內距（單位數為圓形徽章）。

## 運作流程

### 初始化

1. `schemaVersion` 為 `1`；`onCreate` 建立所有資料表並插入 `AppSettings` 單列。
2. 同時插入四個內建 `text` 樣式 `✓`、`1`、`2`、`3`，皆為未釘選，`lastUsedAt` 依序遞減，使 `✓` 排在「最近」最前面。
3. `beforeOpen` 開啟 `PRAGMA foreign_keys = ON`，連動刪除才會生效。

### 連動刪除

- 刪除 `OrderRecords` → 其 `RecordImages` → 其 `PlacedIcons`。
- 刪除 `IconStyles` → 使用該樣式的所有 `PlacedIcons`。
- 刪除 `Restaurants` → 其 `RestaurantImages`。

### 圖標樣式的移除

`removeStyle` 依使用狀況分流：

| 狀況 | 結果 |
|---|---|
| 樣式仍被 `PlacedIcons` 使用 | 設為 `hidden = true` 且取消釘選，成為「歷史圖標」，可用 `restoreStyle` 還原 |
| 樣式未被使用 | 直接刪除；`image` 型樣式回傳其檔名供清理 |

`cleanupHiddenStyles` 在刪除紀錄、刪除圖片、刪除單一放置圖標後執行：隱藏且已無使用的樣式自動刪除。`deleteStyleEverywhere` 則連同所有使用處一併刪除。

### 餐廳儲存

`saveRestaurant` 在單一交易內更新名稱與圖片清單。傳入的 `order` 是最終順序，元素為既有圖片 id（`int`）或新的 `StoredImage`；不在 `order` 內的既有圖片被刪除，其檔名回傳給呼叫端。

## 對外契約

- 被 Riverpod providers 包裝後供畫面使用（見 [狀態與資料流](app-state.md)）。
- `watchRecordSummaries`、`watchRestaurantSummaries` 以 `customSelect` 一次取出圖片數、圖標數與第一張圖（縮圖用），列表畫面不需要逐筆查詢。
- 紀錄列表依 `createdAt` 由新到舊排序；餐廳列表依 `sortOrder`。

## 限制與取捨

- `schemaVersion` 為 `1`，目前沒有任何 schema 遷移步驟。
- 紀錄與餐廳各自保有圖片檔副本，不共用檔案（見 [圖片儲存](image-storage.md)）。
