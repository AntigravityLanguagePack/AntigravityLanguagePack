<p align="center"><img src="../../assets/logo.svg" width="128" alt="Antigravity Language Pack logo"></p>

# Antigravity 語言套件

[English](../../README.md) | [简体中文](README.zh-CN.md) | **繁體中文** | [日本語](README.ja.md) | [한국어](README.ko.md) | [Español](README.es.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Português (Brasil)](README.pt-BR.md) | [Русский](README.ru.md)

為 Windows 和 macOS 上的 Google Antigravity 桌面應用程式提供原生介面語言切換。在 **設定 > 外觀 > 顯示語言** 中選擇語言，立即生效，無需重新啟動。

非官方社群專案，與 Google 無關。

<p align="center"><img src="../../assets/screenshots/zh-TW.png" width="800" alt="繁體中文介面的 Antigravity"></p>

## 語言

英文、簡體中文、繁體中文、日文、韓文、西班牙文、法文、德文、葡萄牙文（巴西）、俄文，或跟隨系統語言。

每種語言包含 5,400 多個字串和 127 個動態文字範本（數量、時間長度、配額）。

## 安裝

從 [Releases](https://github.com/AntigravityLanguagePack/AntigravityLanguagePack/releases) 下載最新套件。

安裝程式會先請你選擇語言：用上下方向鍵選擇，按 Enter 確認。這個語言用於安裝程式，也會成為 Antigravity 的顯示語言。

安裝成功後，安裝程式會自動清理：解壓縮出來的資料夾在安裝視窗關閉後刪除，旁邊的 `agy-i18n-*` 壓縮檔和舊版本資料夾也會一併刪除。若想保留，安裝時加上 `-KeepDownloads`（Windows）或 `--keep-downloads`（macOS）。

### Windows

1. 解壓縮 `agy-i18n-<version>-windows.zip`。若已開啟智慧型應用程式控制，請先在該 zip 上按右鍵，開啟「內容」，勾選 **解除封鎖** 後再解壓縮。
2. 完全結束 Antigravity，包括系統匣圖示。
3. 執行 `install.cmd`。

### macOS

1. 解壓縮 `agy-i18n-<version>-macos.zip`。
2. 結束 Antigravity。
3. 執行 `install.command`。若遭 macOS 阻擋，請按右鍵並選擇「打開」，或執行 `bash install.command`。
4. 若 macOS 回報「終端機」被禁止修改 App，請在 **系統設定 > 隱私權與安全性 > App 管理** 中允許「終端機」，然後重新執行。

## 解除安裝

- Windows：開啟 **設定 > 應用程式**，找到「Antigravity 語言套件」，按 **解除安裝**。也可以按 Win+R，貼上 `%LOCALAPPDATA%\agy-i18n\uninstall.cmd`，再按 Enter。
- macOS：在個人目錄的「應用程式」資料夾中按兩下 **解除安裝 Antigravity 語言套件**（在 Finder 中按 Shift+Command+H，再打開「應用程式」）。也可以在終端機執行 `bash ~/Library/Application\ Support/agy-i18n/uninstall.command`。

原始的 `app.asar` 會逐位元組重建，並以 SHA-256 驗證。

## 更新與自動修復

Antigravity 更新會取代 `app.asar`，進而移除語言套件。以下兩種機制會將其還原：

- **更新橋接。** Antigravity 安裝更新時，一個單次執行的指令碼會等待安裝程式結束，重新套用語言套件，然後重新啟動 Antigravity。
- **自動修復**（預設開啟）。Windows：排程工作 `\agy-i18n\AutoHeal` 於登入時及每 5 分鐘執行一次。macOS：LaunchAgent `com.agy-i18n.autoheal` 於 `app.asar` 變更時及每 5 分鐘執行一次。每次執行僅需數毫秒即結束。若 Antigravity 正在執行，它會等待你結束程式，絕不會強制終止處理程序。

**語言套件自動更新**（預設開啟）。自動修復工作也會檢查 GitHub 上是否發布了新版語言套件，每 12 小時最多檢查一次。發現新版本後會下載、以 GitHub 為該版本公布的 SHA-256 驗證，並在下次 Antigravity 關閉時於背景安裝，完成後會顯示通知。要關閉此功能，安裝時加上 `-NoAutoUpdate`（Windows）或 `--no-auto-update`（macOS）。1.4.3 之前的版本無法自動更新，需要手動安裝一次 1.4.3 或更新版本。

記錄檔：`%LOCALAPPDATA%\agy-i18n\logs`（Windows），`~/Library/Application Support/agy-i18n/logs`（macOS）。

## 運作原理

- 修補程式將檔案附加到 `app.asar`，並在主要進入點加入一行 `require`。不移動任何原始位元組。
- 工作階段預先載入指令碼會在頁面指令碼之前於隔離環境中執行。不使用偵錯連接埠，沒有常駐處理程序。語言套件本身從不連網，只有上面的更新檢查會存取 GitHub。
- 只翻譯 Antigravity 本身的頁面。內嵌瀏覽器頁面和外部網站不受影響。
- 文字在現有文字節點上就地取代，從不新增或移除節點。切換回英文即可還原原文。
- 程式碼、終端機、編輯器、聊天訊息和對話標題一律不翻譯。
- 語言選擇器複製了設定頁面中的原生下拉式選單列，因此字型與樣式和應用程式一致。
- 原生選單、系統匣選單和對話方塊透過影子選單翻譯，Antigravity 本身的標籤查詢仍可正常運作。
- 若已啟用 Electron 的 ASAR 完整性檢查，安裝將會中止。

## 安全性

- 以環境變數 `AGY_I18N=off` 啟動 Antigravity，即可完全略過語言套件。
- 語言套件內部發生任何錯誤時，介面都會維持英文，絕不會讓 Antigravity 無法啟動。
- 使用官方安裝程式重新安裝 Antigravity，一律可以還原原始應用程式。

## 缺少的翻譯

Antigravity 新版本會新增文字。回報方式：

1. 開啟 Antigravity，前往顯示英文文字的頁面。
2. 執行 `extract-strings.cmd`或 `node src/extract-strings.js`。
3. 將桌面上產生的 `agy-missing-strings.json` 附加到 [issue](https://github.com/AntigravityLanguagePack/AntigravityLanguagePack/issues/new?template=missing-translation.yml)。
4. 附上一張顯示未翻譯文字的螢幕擷取畫面。上傳前請裁切或遮蔽個人資訊，例如姓名、電子郵件地址、大頭貼、對話標題、檔案路徑和專案名稱。

此工具只讀取本機介面快取和 `app.asar`，不會做任何修改。

## 開發

```bash
npm install
npm test                                              # unit tests
ELECTRON_BIN=/path/to/electron node test/e2e/run.js   # end-to-end test in real Electron (needs xvfb)
PWSH=/path/to/pwsh bash test/e2e/ps-test.sh           # Windows install/update/uninstall flow
bash test/e2e/mac-test.sh                             # macOS install/update/uninstall flow
npm run release                                       # build release zips
```

修改 `package.json` 中的 `version` 並推送到 `main`，即可透過 GitHub Actions 發布新版本。

## 限制

- 僅支援桌面應用程式。尚不支援 Antigravity IDE（VS Code 分支）。
- Antigravity 新版本新增的文字，在字典更新前會維持英文。

## 授權

MIT
