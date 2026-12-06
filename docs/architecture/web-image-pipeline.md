---
keywords: [pickMenuImages, pickFiles, processImage, askTakeAnother, renderWithIcons, exportImages]
updated: 2026-12-06
---

# 網頁版圖片匯入與匯出

網頁版以瀏覽器的檔案選擇器取圖，並統一轉成長邊不超過 2048px 的 JPEG；匯出時把圖片與圖標合成為全解析度 PNG，再交給 Web Share 或下載。對應 Android 版的 [圖片儲存與匯入](image-storage.md) 與 [匯出與圖片合成](export-rendering.md)。

## 職責

- 負責：開啟檔案或相機選擇器、解碼與縮放、拍照連拍流程、合成 PNG、分享與下載。
- 不負責：圖片的保存（只在記憶體，見 [網頁版的狀態、儲存與頁面導覽](web-app-state.md)）、圖標外觀（共用 `paintSticker`，見 [網頁版圖片畫布與圖標操作](web-canvas-interaction.md)）。

## 組成

| 單元 | 角色 |
|---|---|
| `pickFiles` | 建立隱藏的 `<input type=file accept=image/*>`，可設多選與 `capture=environment`；選取時回傳檔案，`cancel` 事件時回傳空清單 |
| `processImage` | 解碼、縮放並重新編碼為 JPEG |
| `pickMenuImages` | 取圖入口：`gallery`（多選）或 `camera`（連拍） |
| `renderWithIcons` | 把一張圖與其圖標合成為 PNG |
| `exportImages` | 逐張合成，再讓使用者選分享或下載 |

## 運作流程

### 匯入

1. `pickFiles` 必須在使用者點擊的處理函式內同步呼叫，瀏覽器才允許開啟選擇器；來源選單的按鈕因此直接呼叫取圖，不經過 `await`。
2. `processImage` 以 `createImageBitmap` 解碼並套用 EXIF 方向；失敗時改用 `<img>` 解碼。
3. 長邊超過 2048px 時等比縮小，不放大；先以白色填底（JPEG 無透明），再以品質 `0.9` 輸出 JPEG。輸出圖已是正向，不帶 EXIF 方向。
4. 相簿來源為多選；拍照來源每拍完一張就以 `askTakeAnother` 詢問是否再拍。「再拍一張」按鈕的點擊處理函式同步開啟下一次拍攝，延續使用者手勢。
5. 單張解碼或編碼失敗時略過，結束後以提示顯示失敗張數；使用者取消則保留已取得的圖片。

### 匯出

1. 主畫面選單的「分享／下載圖片」；紀錄有多張圖時先選「目前這張」或「全部」。
2. 顯示「處理中…」，逐張呼叫 `renderWithIcons`，每張之間讓出一個事件迴圈以便畫面更新；任一張失敗則顯示「合成失敗」並結束。
3. `renderWithIcons` 以原圖解析度建立畫布並繪製底圖；縮放係數為「圖片寬度 ÷ 畫布容器目前顯示寬度」，使圖標看起來等同於畫面上的大小；依 `x`、`y` 乘上圖片寬高定位，樣式已不存在者略過；輸出 PNG。
4. 合成結束後顯示底部選單，需要使用者再點一次：

| 選項 | 條件 | 行為 |
|---|---|---|
| 分享… | `navigator.canShare` 接受這批檔案時才出現 | `navigator.share` 傳送檔案（檔名 `order_<序號>.png`）；使用者取消不提示，其他錯誤提示「無法開啟分享」 |
| 下載圖片 | 一律出現 | 逐張以 `<a download>` 下載，間隔 250ms；檔名為「紀錄名稱_序號.png」，紀錄名稱中檔名不允許的字元換成 `_`，完成後提示「已下載 N 張」 |

## 對外契約

- 依賴瀏覽器的 `createImageBitmap`、Canvas 2D、`<input type=file>`、Web Share（選用）。
- 取圖結果以 `store` 的 `addImages` 或 `createRecord` 寫入。

## 限制與取捨

- 沒有「存到相簿」：瀏覽器無法寫入相簿，只能分享或下載。
- 分享需要使用者手勢與安全環境（HTTPS 或 localhost）；匯出為兩段式，合成完成後須再點一次才會分享或下載。
- 合成在主執行緒進行，張數多時耗時，只有轉圈提示，沒有取消。
- 無法解碼的格式（例如部分瀏覽器上的 HEIC）會被略過並提示失敗。
- 取消拍照或選檔依賴 `<input>` 的 `cancel` 事件；不支援的瀏覽器不會回報取消。
- 輸出一律為 JPEG，原圖的 PNG 或其他格式不保留。
