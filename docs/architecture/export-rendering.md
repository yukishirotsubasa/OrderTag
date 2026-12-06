---
keywords: [exportImages, renderWithIcons, ExportTarget, Gal.putImage, SharePlus]
updated: 2026-12-06
---

# 匯出與圖片合成

匯出把菜單圖片與其上的圖標合成為全解析度 PNG，再交給系統分享面板或存進相簿。入口是 `exportImages`，合成由 `renderWithIcons` 完成。

## 職責

- 負責：逐張合成、暫存檔管理、分享與存相簿、進度與結果提示。
- 不負責：決定匯出哪幾張（主畫面詢問「目前這張」或「全部」）；圖標外觀（共用 `paintSticker`，見 [主畫面圖片畫布與圖標操作](canvas-interaction.md)）。

## 運作流程

1. 顯示「處理中…」的 SnackBar（持續時間 5 分鐘，合成結束即關閉）。
2. 讀取所有圖標樣式與設定；清除暫存目錄中檔名以 `order_` 開頭的舊匯出檔。
3. 對每張圖呼叫 `renderWithIcons`：
   1. 以原圖解析度建立畫布並繪製底圖。
   2. 縮放係數為 `圖片寬度 / 螢幕寬度`，使圖標看起來等同圖片填滿螢幕寬時的大小。
   3. 依 `x`、`y` 乘上圖片寬高定位每個圖標；樣式已不存在者略過；圖片型圖標以 512px 載入。
   4. 輸出 PNG 位元組。
4. 寫入暫存檔 `order_<imageId>_<毫秒時間戳>.png`。
5. 依 `ExportTarget` 分流：

| 目標 | 行為 |
|---|---|
| `share` | 以 `SharePlus` 一次分享所有檔案 |
| `gallery` | 檢查並要求相簿權限，逐檔 `Gal.putImage`，成功顯示「已存到相簿」；`GalException` 時顯示「無法存到相簿（原因）」並觸發 `Haptics.error` |

## 對外契約

- 依賴 `share_plus`、`gal`、`path_provider`。
- Android 10（API 29）及以下存相簿需 `WRITE_EXTERNAL_STORAGE`，清單中以 `maxSdkVersion="29"` 宣告。

## 限制與取捨

- 全解析度合成在主執行緒上進行，張數多時耗時，只有進度提示、無取消。
- 匯出檔只放在暫存目錄，下一次匯出開始時被清除。
