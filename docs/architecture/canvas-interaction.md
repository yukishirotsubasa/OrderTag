---
keywords: [ImageCanvas, MainScreen, movePlacedIcon, placeIcon, _minHitSize, measureSticker, paintSticker]
updated: 2026-12-06
---

# 主畫面圖片畫布與圖標操作

主畫面把菜單圖片顯示在可縮放的畫布上，圖標以圖片的正規化座標貼在其上。`ImageCanvas` 負責手勢判定與圖標繪製，`MainScreen` 負責放置、移動、刪除等模式。

## 職責

- `ImageCanvas`：縮放平移、命中判定、拖曳圖標、回報點擊座標。
- `MainScreen`：目前圖片索引、放置／移動／刪除模式、圖片輪播、紀錄選單。
- 不負責：寫入資料庫以外的持久化；圖標外觀由 `measureSticker` 與 `paintSticker` 決定，畫布與匯出共用同一組函式。

## 組成

| 單元 | 角色 |
|---|---|
| `ImageCanvas` | `InteractiveViewer`（縮放 1–8 倍）加上一層不攔截事件的圖標層 |
| `ShortcutBar` | 快捷列，選取樣式後進入放置模式 |
| `ImageCarousel` | 圖片輪播：選圖、長按後左移／右移／刪除、新增圖片 |
| `IconSticker`、`paintSticker` | 圖標繪製；文字、數字、Emoji、圖片四種外觀 |

## 運作流程

### 座標系

圖標位置 `PlacedIcons.x`、`PlacedIcons.y` 是相對於圖片本身的 0..1 座標。畫布先以 `BoxFit.contain` 算出圖片矩形，再用 `InteractiveViewer` 的變換矩陣換算成螢幕位置，所以縮放與平移時圖標跟著圖片走；圖標的螢幕尺寸不隨縮放改變。

### 手勢判定

畫布用 `Listener` 直接處理原始指標，而不是為每個圖標掛手勢辨識器：

1. 單指按下時以 `_hitIcon` 找出手指下的圖標；命中區至少 `_minHitSize`（44dp），多個重疊時取中心最近者。
2. 按在圖標上時鎖定平移，避免拖圖標同時拖動圖片。
3. 移動超過 `kTouchSlop` 才算拖曳；放開時以 `onIconDragged` 提交新位置。
4. 沒有移動則為點擊：命中圖標觸發 `onTapIcon`，否則在圖片範圍內觸發 `onTapImage`。
5. 拖曳中第二根手指落下時取消圖標手勢，改交給雙指縮放。

### 主畫面模式

| 模式 | 進入 | 點擊圖片時 | 離開 |
|---|---|---|---|
| 放置 | 點快捷列樣式（再點一次取消） | 呼叫 `placeIcon` 放下一個，隨即離開放置模式 | 放下後、系統返回 |
| 移動 | 點一下已放置的圖標 | 呼叫 `movePlacedIcon` 移到點擊處，隨即離開移動模式 | 移動後、點同一圖標、切換圖片、系統返回 |
| 刪除確認 | 移動模式下按垃圾桶 | — | 確認刪除或取消 |
| 輪播 | 點底部頁碼 | — | 確認、系統返回 |

放置模式與移動模式互斥。系統返回鍵先清除目前模式，沒有模式時才離開頁面。

### 圖片切換

底部列的左右鍵循環切換圖片（首尾相接，繞圈時震動較強）；頁碼按鈕開啟輪播。切換圖片會退出移動模式。

## 對外契約

- 讀取：`placedIconsProvider`、`iconStylesProvider`、`settingsProvider`（見 [狀態與頁面導覽](app-state.md)）。
- 寫入：`AppDatabase` 的 `placeIcon`、`movePlacedIcon`、`deletePlacedIcon`、`addRecordImages`、`deleteRecordImage`、`reorderRecordImages`。
- 震動回饋統一經 `Haptics`，分 `tick`、`tap`、`confirm`、`error` 四級；`tick` 在 60ms 內有其他震動時會被丟棄。

## 限制與取捨

- 圖標命中判定只看 `PlacedIcons` 的中心點與圖標大小，不做像素級判定。
- 刪除圖片時，其上的圖標隨外鍵連動刪除，沒有復原機制。
