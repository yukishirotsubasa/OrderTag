---
keywords: [ImageStore, pickMenuImages, StoredImage, duplicate, deleteAll, _maxSide]
updated: 2026-12-06
---

# 圖片儲存與匯入

所有圖片（菜單、餐廳副本、圖標圖片）都以檔案形式存在 App 私有目錄，由 `ImageStore` 管理；資料庫只存檔名。匯入流程由 `pickMenuImages` 負責，涵蓋拍照與相簿多選。

## 職責

- `ImageStore` 負責：建立目錄、產生唯一檔名、複製匯入、複製副本、刪除檔案、統計總容量、量測圖片尺寸。
- `ImageStore` 不負責：判斷檔案是否仍被引用。引用關係由 `AppDatabase` 的刪除方法回傳（見 [資料模型與資料庫](data-model.md)）。

## 組成

| 單元 | 角色 |
|---|---|
| `ImageStore.open` | 在應用程式文件目錄下建立 `images` 子目錄並回傳實例 |
| `ImageStore.import` | 複製外部檔案進目錄，回傳 `StoredImage`（檔名、寬、高） |
| `ImageStore.duplicate` | 複製已存圖片為新檔，使兩個擁有者不共用同一檔案 |
| `ImageStore.deleteAll` | 刪除一組檔名，不存在的檔案略過 |
| `ImageStore.totalBytes` | 目錄內所有檔案的總位元組數（設定頁顯示） |
| `pickMenuImages` | 取圖入口：`PickSource.camera` 或 `PickSource.gallery` |
| `pickIconImage` | 為圖標選一張圖，縮至 512px |

## 運作流程

1. `pickMenuImages` 透過 `image_picker` 取圖，長邊上限 `2048`、品質 `90`。
2. 相簿來源為多選；拍照來源每拍完一張就詢問是否再拍一張，直到使用者拒絕或取消相機。
3. 每張結果經 `ImageStore.import` 複製進 `images` 目錄，再刪除 `image_picker` 留在快取的暫存檔。
4. 檔名由微秒時間戳與隨機數組成，沿用原副檔名（無副檔名時為 `.jpg`）。
5. 尺寸以完整解碼取得，EXIF 方向已套用，與 `Image.file` 顯示的大小一致。

### 權限被拒

相機或相簿權限被拒（`camera_access_denied`、`photo_access_denied`）時，顯示附「前往設定」的 SnackBar，並保留已取得的圖片。「前往設定」透過 `MethodChannel('ordertag/system')` 的 `openAppSettings` 開啟系統的應用程式詳細資料頁。

### 檔案生命週期

- 從常用餐廳新增紀錄、把紀錄存成常用餐廳時，都先對每張圖呼叫 `duplicate`，再寫入資料庫。
- 刪除紀錄、圖片、餐廳或樣式後，呼叫端把回傳的檔名交給 `deleteAll`。
- 餐廳編輯畫面放棄修改時，刪除本次新增但未儲存的檔案。

## 對外契約

- 依賴 `path_provider`（取得目錄）與 `image_picker`。
- 被主畫面、餐廳編輯、圖標編輯器與匯出流程使用（匯出用 `ImageStore.file` 讀檔）。

## 限制與取捨

- 圖片檔與資料庫列之間沒有一致性掃描；檔案只在呼叫端取得回傳檔名後才被刪除。
- 匯入時不會重新編碼；縮放與壓縮由 `image_picker` 完成。
