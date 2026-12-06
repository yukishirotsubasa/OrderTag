---
keywords: [flutter pub get, flutter run, build_runner, flutter test, AppDatabase]
updated: 2026-12-06
---

# 如何在本機執行與測試 App

從取得原始碼到在 Android 裝置上跑起 App、執行測試，以及修改資料庫 schema 後重新產生程式碼。

## 前置條件

- Flutter 3.41.8（Dart 3.11.5）以上。
- Android SDK 與 JDK 17。
- Android 實機或模擬器，API 24（Android 7.0）以上。

## 步驟

1. 安裝相依套件。預期：`pub get` 成功結束。

```powershell
flutter pub get
```

2. 連上裝置後執行。預期：App 啟動；沒有任何紀錄時主畫面只有「新增」按鈕。

```powershell
flutter run
```

### 修改資料庫 schema 之後

`AppDatabase` 所在檔案修改後，需重新產生 drift 程式碼；產生結果已納入版本控制，需一併提交。

```powershell
dart run build_runner build --delete-conflicting-outputs
```

## 驗證

```powershell
flutter test
```

測試涵蓋資料庫行為、對話框與圖片畫布的 widget 測試。widget 測試以 override 注入 `databaseProvider` 與 `imageStoreProvider`。

## 常見問題

- drift 版本被限制在 `>=2.34.4 <2.35.0`：升到 2.35 以上時 `drift_dev` 需要的 `meta` 版本與 Flutter 3.41.8 SDK 固定的版本衝突，`pub get` 會失敗。
