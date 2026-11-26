---
keywords: [Flutter, Dart, Riverpod, drift, image_picker, share_plus]
updated: 2026-11-26
---

# 技術棧

## 選型

| 層級 | 選用 | 版本 | 用途 |
|---|---|---|---|
| 語言／框架 | Flutter（Dart） | Flutter 3.41.8 / Dart 3.11.5 | Android App 主體 |
| 狀態管理 | flutter_riverpod | ^2.6.1 | 畫面狀態與資料存取注入 |
| 資料庫 | drift（SQLite）+ drift_flutter、drift_dev、build_runner | drift `>=2.34.4 <2.35.0` | 紀錄、圖片、圖標樣式、已放置圖標、常用餐廳 |
| 檔案路徑 | path_provider、path | ^2.1.6、^1.9.1 | App 私有目錄存放圖片 |
| 取圖 | image_picker | ^1.2.4 | 拍照、相簿多選（Android Photo Picker） |
| 縮放 | `InteractiveViewer`（Flutter 內建） | - | 點餐圖片縮放與平移 |
| 分享 | share_plus | ^13.3.1 | 匯出圖片走系統分享面板 |
| 存到相簿 | gal | ^3.0.1 | 匯出圖片寫入相簿；API 29 以下需 `WRITE_EXTERNAL_STORAGE`（`maxSdkVersion` 29） |
| 工具 | collection | ^1.19.1 | 清單比較 |
| Android | `applicationId` `com.ordertag.app`、`minSdk` 24、直向鎖定 | - | 見 `android/app/build.gradle.kts`、`AndroidManifest.xml` |

drift 上限鎖在 2.35 之前：`flutter pub add` 解析失敗訊息指出 drift ≥2.35.0 搭配 drift_dev 需要 `meta ^1.18.0`，而 Flutter 3.41.8 SDK 固定 `meta 1.17.0`（2026-11-26 執行 `flutter pub add drift dev:drift_dev` 得知）。升級 Flutter 後可重新評估。

## 決策紀錄

- `2026-11-26` 選用 Flutter；未選 Kotlin + Jetpack Compose、React Native（Expo）
- `2026-11-26` 選用 Riverpod、drift、image_picker、`InteractiveViewer`、share_plus
- `2026-11-26` 選用 `applicationId` `com.ordertag.app`；未選 `com.example.order_tag`
- `2026-11-26` 選用 gal 作為存到相簿的套件
