# KOKO_APP_Exercise

一個使用 Xcode 建立的 iOS 練習專案。此倉庫包含 App 原始碼（`KOKO_APP_Exercise/`）與專案檔（`KOKO_APP_Exercise.xcodeproj`）。

## 快速開始
- 使用 Xcode 開啟 `KOKO_APP_Exercise.xcodeproj`。
- 在工具列選擇模擬器或已連接的裝置。
- 執行 Build & Run。

## 專案結構
- `KOKO_APP_Exercise/`：App 原始碼（Swift 檔、Storyboard、Assets）。
- `KOKO_APP_Exercise.xcodeproj/`：Xcode 專案設定檔。
- `Assets.xcassets/`：圖像與顏色Assets。
- `Networking/`：API 與網路層。
- `朋友頁面/`、`選擇首頁/`：功能模組（畫面、ViewModel、Storyboard/XIB）。

## 相依套件
- 由 Swift Package Manager 管理。鎖定版本請見 `KOKO_APP_Exercise.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved`。

## 功能說明
- 首頁情境選擇：使用 `UIPickerView` 選擇三種情境（無好友／好友〈無邀請〉／好友＋邀請），點擊 Go 進入分頁頁面。
- 朋友頁面頭部：顯示使用者名稱與 KOKO ID；邀請數以徽章呈現；邀請中清單以 `UIStackView` 動態渲染在 `tableHeaderView`（高度依筆數調整）。
- 好友列表與搜尋：列表首列為搜尋列；支援姓名關鍵字過濾（使用 `localizedStandardContains`），清空搜尋時自動關閉鍵盤並重整列表。
- 列表項目狀態：依 `status` 顯示按鈕狀態（0＝「邀請送出」、1＝顯示更多圖示、2＝「邀請中」）；並依 `isTop` 顯示常用標記圖示。
- 下拉更新：透過 `UIRefreshControl` 依目前情境重新抓取資料並刷新畫面。
- 情境資料來源：
  - 無好友：`friend4.json` 搭配 `man.json`
  - 好友（無邀請）：合併 `friend1.json`、`friend2.json` 搭配 `man.json`
  - 好友＋邀請：`friend3.json` 搭配 `man.json`
- 合併規則：以 `fid` 去重，若重複則取 `updateDate` 較新者；日期格式同時支援 `yyyyMMdd` 與 `yyyy/MM/dd`。
- 網路層：使用 Alamofire + Combine（`publishDecodable`）實作請求與 Publisher 版本，方便並行組裝資料流。

## 系統需求
- Xcode：版本依據您的本機開發環境。
- iOS Deployment Target：請參考 Xcode 專案設定。

## 開發提示
- `.gitignore` 已針對 macOS、Xcode、SwiftPM、CocoaPods、Carthage、Fastlane 等常見產出與使用者特定檔案進行排除。
- 若日後加入 CocoaPods 或 Carthage，現有 `.gitignore` 已涵蓋常見資料夾。
- 圖片資產位於 `Assets.xcassets/`，請維持檔名與倍率規則（@2x/@3x）。

## 執行與除錯
- Xcode 選單 `Product > Clean Build Folder` 可清理組建暫存。
- 如遇套件解析問題，可於 `File > Packages > Reset Package Caches` 後重新建置。

