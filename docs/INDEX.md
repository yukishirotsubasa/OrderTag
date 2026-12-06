# 文件索引

> docs/ 只記錄已實作內容。文件描述的行為即為專案當前行為。

## architecture

- [資料模型與資料庫](architecture/data-model.md) — 資料表、連動刪除、圖標樣式隱藏與清理規則、餐廳儲存方式。
  關鍵字：`AppDatabase`, `IconStyles`, `PlacedIcons`, `cleanupHiddenStyles`, `removeStyle`, `saveRestaurant`
- [圖片儲存與匯入](architecture/image-storage.md) — 圖片檔的儲存目錄、匯入縮放、副本與清理、權限被拒的處理。
  關鍵字：`ImageStore`, `pickMenuImages`, `StoredImage`, `duplicate`, `deleteAll`, `_maxSide`
- [狀態與頁面導覽](architecture/app-state.md) — Riverpod providers、啟動注入、快捷列計算、圖標大小換算與頁面切換。
  關鍵字：`databaseProvider`, `currentRecordIdProvider`, `computeShortcuts`, `iconHeightFor`, `pageProvider`, `AppPage`
- [主畫面圖片畫布與圖標操作](architecture/canvas-interaction.md) — 正規化座標、手勢判定、放置／移動／刪除模式與輪播。
  關鍵字：`ImageCanvas`, `MainScreen`, `movePlacedIcon`, `placeIcon`, `_minHitSize`, `paintSticker`
- [匯出與圖片合成](architecture/export-rendering.md) — 全解析度合成圖標、分享與存到相簿的流程。
  關鍵字：`exportImages`, `renderWithIcons`, `ExportTarget`, `Gal.putImage`, `SharePlus`
- [網頁版的狀態、儲存與頁面導覽](architecture/web-app-state.md) — 網頁版的 `store`、`localStorage` 與記憶體的分界、連動規則、hash 路由與主畫面模式，以及與 Android 版的差異。
  關鍵字：`store`, `ordertag.web.v1`, `computeShortcuts`, `removeStyle`, `cleanupHiddenStyles`, `hashchange`
- [網頁版圖片畫布與圖標操作](architecture/web-canvas-interaction.md) — 網頁版 `Stage` 的座標系、Pointer Events 手勢判定、滾輪縮放與圖片輪播。
  關鍵字：`Stage`, `stickerCanvas`, `measureSticker`, `paintSticker`, `MIN_HIT_SIZE`, `TOUCH_SLOP`
- [網頁版圖片匯入與匯出](architecture/web-image-pipeline.md) — 網頁版的檔案選擇器取圖、縮放為 JPEG、合成 PNG，以及 Web Share 與下載。
  關鍵字：`pickMenuImages`, `pickFiles`, `processImage`, `askTakeAnother`, `renderWithIcons`, `exportImages`

## guides

- [如何在本機執行與測試 App](guides/local-development.md) — 安裝相依、執行、測試與重新產生 drift 程式碼。
  關鍵字：`flutter pub get`, `flutter run`, `build_runner`, `flutter test`, `AppDatabase`
- [如何在本機執行與建置網頁版](guides/web-local-development.md) — 網頁版的安裝、開發伺服器、建置、預覽，以及在手機上開啟開發版的方式。
  關鍵字：`npm install`, `npm run dev`, `npm run build`, `npm run preview`, `BASE_PATH`

## operations

- [Android 建置與打包](operations/android-build.md) — 應用程式識別、權限、release APK 指令與輸出檔名、簽章狀態。
  關鍵字：`flutter build apk`, `applicationVariants`, `signingConfig`, `minSdk`, `applicationId`, `ordertag/system`
- [網頁版部署到 GitHub Pages](operations/web-deploy.md) — GitHub Actions workflow 的觸發條件、建置內容、首次啟用設定與故障排除。
  關鍵字：`workflow_dispatch`, `github-pages`, `BASE_PATH`, `npm ci`, `upload-pages-artifact`, `deploy-pages`
