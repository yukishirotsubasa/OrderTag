# 點餐小幫手（OrderTag）

在菜單照片上釘圖標、標出要點的餐點的 Android App。拍下或選取紙本菜單，在品項上貼上「✓」「2」「小辣」或同行者的頭像，點餐時直接拿給店員或朋友確認。常去的店可以把菜單存成「常用餐廳」，下次免拍照直接套用。

- 平台：Android 7.0（API 24）以上，手機直式；另有[網頁版原型](#網頁版原型)
- 資料：全部存在本機，不需網路、不需帳號
- 介面語言：正體中文

## 功能

### 點餐紀錄

- 從**拍照**、**相簿（可多選）** 或**常用餐廳**新增紀錄，自動命名（`2026-11-26 12:30`／`好味便當 2026/11/26`），之後可改名
- 一筆紀錄可放多張菜單圖片，可加圖、刪圖、調整順序
- 開 App 自動回到上次開啟的紀錄
- 圖片匯入時複製到 App 私有目錄並壓縮成長邊 2048px 的 JPEG，刪掉相簿原檔不影響

### 圖標

- 四種類型：文字、數字（圓形徽章）、Emoji、圖片（裁成圓形，適合放人像）
- 貼紙式外觀（白描邊＋深色外框），在任何菜單背景上都看得清楚
- 圖標在螢幕上固定大小，縮放菜單時不會跟著變大變小；可設全域大小（0.5×–2×）與個別覆寫
- 快捷列分「常用」（手動釘選、可排序）與「最近」（最近用過的 N 個，3–10 可調）

### 放置與移動

- 點快捷列圖標 → 點菜單位置，放下一個
- 直接拖曳已放置圖標即可移動；點一下進入移動模式，可點目標位置移過去或刪除
- 圖標位置以圖片的正規化座標儲存，雙指縮放、平移時會跟著圖片走

### 常用餐廳

- 把紀錄的菜單圖片（不含圖標）存成常用餐廳
- 編輯畫面可改名、增刪圖片、拖曳排序，按「儲存」才生效，離開時會詢問是否放棄修改

### 匯出

- 將圖片與其上的圖標合成為 PNG，可「分享」（系統分享面板，例如 LINE）或「存到相簿」
- 可選只匯出目前這張或全部

### 防誤刪

所有刪除動作（紀錄、圖片、圖標、常用餐廳、歷史圖標）一律需要再次確認。已用在紀錄上的圖標樣式被刪除時改為隱藏到「歷史圖標」，可還原。

## 網頁版原型

[`webapp/`](webapp/) 是同一個點餐流程的網頁輕量版：不用安裝、開網址即用。以 TypeScript + [Vite](https://vite.dev/) 實作、不使用框架，與 Android 版是各自獨立的程式碼，建置後約 18 KB（gzip）。

| 項目 | 網頁版 |
|---|---|
| 點餐紀錄、圖片、已放置圖標 | 只存在記憶體，重新整理或關閉分頁後消失 |
| 圖標庫（文字、數字、Emoji）與設定 | 存在瀏覽器的 `localStorage` |
| 圖片圖標、常用餐廳 | 不支援 |
| 存到相簿 | 無法使用，改為分享（Web Share）或下載圖片 |
| 震動回饋 | 僅 Android 瀏覽器有效 |

```powershell
cd webapp
npm install
npm run dev
```

推送到 `master`／`main` 且變動 `webapp/` 時，GitHub Actions 會建置並部署到 GitHub Pages（首次需在 repository 的 Settings → Pages 把 Source 設為 GitHub Actions）。詳見 [`docs/`](docs/INDEX.md) 的網頁版文件。

## 技術棧

| 項目 | 選用 |
|---|---|
| 框架 | Flutter 3.41.8 / Dart 3.11.5 |
| 狀態管理 | [flutter_riverpod](https://pub.dev/packages/flutter_riverpod) |
| 資料庫 | [drift](https://pub.dev/packages/drift)（SQLite） |
| 取圖 | [image_picker](https://pub.dev/packages/image_picker)（相機、Android Photo Picker） |
| 分享／存圖 | [share_plus](https://pub.dev/packages/share_plus)、[gal](https://pub.dev/packages/gal) |

> drift 鎖在 `<2.35.0`：drift ≥2.35 搭配 drift_dev 需要 `meta ^1.18.0`，但 Flutter 3.41.8 SDK 固定 `meta 1.17.0`。升級 Flutter 後可再評估。

## 開始開發

### 需求

- Flutter 3.41.8（Dart 3.11.5）以上
- Android SDK、JDK 17
- Android 實機或模擬器（API 24+）

### 執行

```powershell
flutter pub get
```

```powershell
flutter run
```

### 修改資料庫 schema 後

`lib/data/database.g.dart` 為 drift 產生的程式碼，已一併提交。修改 `lib/data/database.dart` 後需重新產生：

```powershell
dart run build_runner build --delete-conflicting-outputs
```

### 測試

```powershell
flutter test
```

### 建置 APK

```powershell
flutter build apk --release
```

產物以 `order-tag-<buildType><versionName>.apk`（如 `order-tag-release1.0.1.apk`）命名，位於 `build/app/outputs/apk/release/`；`build/app/outputs/flutter-apk/app-release.apk` 為 Flutter 工具用的同一份固定名稱副本。版號在 `pubspec.yaml` 的 `version`。

> 目前 release 建置使用 debug 簽章（見 `android/app/build.gradle.kts`），僅適合自行安裝測試。要上架 Google Play 需另外設定正式簽章，keystore 與 `key.properties` 已在 `.gitignore` 中排除。

## 專案結構

```
lib/
├── main.dart, app.dart        # 進入點與 MaterialApp 設定
├── data/                      # drift 資料庫、圖片匯入與儲存、Riverpod providers
├── features/
│   ├── main_screen/           # 主畫面：圖片畫布、快捷列、選圖輪播
│   ├── records/               # 點餐紀錄列表
│   ├── restaurants/           # 常用餐廳列表與編輯
│   ├── icons/                 # 圖標庫與圖標建立器
│   ├── export/                # 合成圖片、分享、存到相簿
│   ├── settings/              # 設定頁
│   └── navigation.dart        # 側邊抽屜與新增選單
└── widgets/                   # 共用元件：貼紙繪製、縮圖、確認對話框
test/                          # 資料庫與 widget 測試
webapp/                        # 網頁版原型（TypeScript + Vite），獨立於 Flutter 專案
.github/workflows/             # 網頁版部署到 GitHub Pages 的 workflow
docs/                          # 已實作內容的說明文件（從 INDEX.md 開始）
project-planning/              # 產品、技術選型與各功能／畫面的設計文件
```

## 設計文件

完整的需求、互動流程與決策紀錄放在 [`project-planning/`](project-planning/)，從 [`planning-index.md`](project-planning/planning-index.md) 開始看：

- [`product.md`](project-planning/product.md)：產品目標、目標使用者、全域約束
- [`tech-stack.md`](project-planning/tech-stack.md)：技術選型與版本限制
- `design/feature-*.md`：各功能設計（紀錄、圖標樣式、放置、常用餐廳、匯出）
- `design/ui-*.md`：各畫面設計
