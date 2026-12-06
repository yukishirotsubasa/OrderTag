---
keywords: [flutter build apk, applicationVariants, signingConfig, minSdk, applicationId, ordertag/system]
updated: 2026-12-06
---

# Android 建置與打包

說明 Android 應用程式識別、建置 release APK 的指令、輸出檔名，以及目前的簽章與權限狀態。

## 設定項

| 名稱 | 值 | 說明 |
|---|---|---|
| `applicationId` | `com.ordertag.app` | 套件識別，Kotlin 原始碼的 namespace 同值 |
| `minSdk` | `24` | Android 7.0 |
| `targetSdk`、`versionCode`、`versionName` | 取自 Flutter 的設定 | 版本名稱來自 `pubspec.yaml` 的 `version` |
| 畫面方向 | 固定直式 | `MainActivity` 的 `screenOrientation` 為 `portrait` |
| Java／Kotlin 目標 | 17 | |

### 權限

| 權限 | 條件 | 用途 |
|---|---|---|
| `WRITE_EXTERNAL_STORAGE` | 僅 API 29 及以下 | `gal` 在舊版 Android 存相簿 |

相機與相簿權限由 `image_picker` 於執行時處理；沒有網路權限。

### 原生橋接

`MainActivity` 註冊 `MethodChannel` `ordertag/system`，目前只實作 `openAppSettings`：開啟本 App 的系統詳細資料頁。其他方法回傳 `notImplemented`。

## 操作步驟

1. 建置 release APK。預期：指令以成功結束。

```powershell
flutter build apk --release
```

2. 取得產物。Gradle 以 `applicationVariants` 將 APK 命名為 `order-tag-<buildType><versionName>.apk`，例如 `order-tag-release1.0.0.apk`，位於 Gradle 輸出的 `apk/release` 目錄。Flutter 另有一份固定名稱 `app-release.apk` 供 flutter 工具使用。

## 驗證與觀測

- APK 檔名中的版本應與 `pubspec.yaml` 的 `version` 名稱相同。
- 安裝後 App 標題為「點餐小幫手」。

## 故障排除

| 徵狀 | 可能原因 | 處理 |
|---|---|---|
| 無法上架 Google Play | release 建置使用 debug 簽章（`signingConfig` 取自 `debug`） | 此 APK 僅適合自行安裝測試；Gradle 設定中沒有正式簽章 |
| 找不到預期檔名的 APK | 查看的是 Flutter 複製的 `app-release.apk` | 到 Gradle 的 `apk/release` 輸出目錄找 `order-tag-*` |
