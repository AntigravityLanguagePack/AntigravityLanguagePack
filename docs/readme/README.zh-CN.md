<p align="center"><img src="../../assets/logo.svg" width="128" alt="Antigravity Language Pack logo"></p>

# Antigravity 语言包

[English](../../README.md) | **简体中文** | [繁體中文](README.zh-TW.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Español](README.es.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Português (Brasil)](README.pt-BR.md) | [Русский](README.ru.md)

为 Windows 和 macOS 上的 Google Antigravity 桌面应用提供原生界面语言切换。在 **设置 > 外观 > 显示语言** 中选择语言，立即生效，无需重启。

非官方社区项目，与 Google 无关。

<p align="center"><img src="../../assets/screenshots/zh-CN.png" width="800" alt="简体中文界面的 Antigravity"></p>

## 语言

英语、简体中文、繁体中文、日语、韩语、西班牙语、法语、德语、葡萄牙语（巴西）、俄语，或跟随系统语言。

每种语言包含 5,400 多条字符串和 127 个动态文本模板（数量、时长、配额）。

## 安装

从 [Releases](https://github.com/AntigravityLanguagePack/AntigravityLanguagePack/releases) 下载最新安装包。

安装程序会先让你选择语言：用上下方向键选择，按回车确认。这个语言用于安装程序，也会成为 Antigravity 的显示语言。

安装成功后，安装程序会自动清理：解压出来的文件夹在安装窗口关闭后删除，旁边的 `agy-i18n-*` 压缩包和旧版本文件夹也会一并删除。若想保留，安装时加 `-KeepDownloads`（Windows）或 `--keep-downloads`（macOS）。

**点 Star 提示。** 在安装窗口里装完时，安装程序会问要不要给本项目点 Star。如果装了 GitHub CLI（`gh`）并已登录，按回车会用你的 GitHub 账号点 Star；否则按回车会打开 GitHub 页面。按 `n` 跳过。只问一次；使用 `-NonInteractive`（Windows）或 `--non-interactive`（macOS）安装时不会问。

### Windows

1. 解压 `agy-i18n-<version>-windows.zip`。如果已开启智能应用控制，请先右键单击该 zip，打开“属性”，勾选 **解除锁定** 后再解压。
2. 完全退出 Antigravity，包括托盘图标。
3. 运行 `install.cmd`。

### macOS

1. 解压 `agy-i18n-<version>-macos.zip`。
2. 退出 Antigravity。
3. 运行 `install.command`。如果被 macOS 阻止，请右键单击并选择“打开”，或运行 `bash install.command`。
4. 如果 macOS 提示“终端”被阻止修改 App，请在 **系统设置 > 隐私与安全性 > App 管理** 中允许“终端”，然后重新运行。

### 让 AI 智能体帮你安装

把下面这段话发给 AI 编程智能体（例如 Antigravity 自带的智能体）。它会下载并校验安装包，然后打开安装窗口；语言由你选择，Antigravity 也由你自己退出。

```text
帮我在这台电脑上安装 Antigravity 语言包（https://github.com/AntigravityLanguagePack/AntigravityLanguagePack）：
1. 检查操作系统。只支持 Windows 和 macOS；其他系统请停下并告诉我。
2. 读取 https://api.github.com/repos/AntigravityLanguagePack/AntigravityLanguagePack/releases/latest，把 agy-i18n-<版本>-windows.zip 或 agy-i18n-<版本>-macos.zip 下载到我的“下载”文件夹。
3. 计算文件的 SHA-256，与发布数据中该文件的 "digest" 字段比对。不一致就删除文件并停止。
4. 在 zip 旁边解压。Windows 上先对 zip 运行 Unblock-File。
5. 在新窗口中打开安装程序，不要在这里运行。Windows：Start-Process "<解压后的文件夹>\install.cmd"。macOS：open "<解压后的文件夹>/install.command"。不要关闭或结束 Antigravity，安装程序会等我自己退出。
6. 告诉我在安装窗口里选择语言，并在它提示时退出 Antigravity。安装结束时，安装程序会问要不要在 GitHub 上给项目点 Star。
```

## 卸载

- Windows：打开 **设置 > 应用**，找到“Antigravity 语言包”，点 **卸载**。也可以按 Win+R，粘贴 `%LOCALAPPDATA%\agy-i18n\uninstall.cmd`，按回车。
- macOS：在个人目录的“应用程序”文件夹中双击 **卸载 Antigravity 语言包**（在访达中按 Shift+Command+H，再打开“应用程序”）。也可以在终端运行 `bash ~/Library/Application\ Support/agy-i18n/uninstall.command`。

原始 `app.asar` 会逐字节重建，并通过 SHA-256 校验。

## 更新与自动修复

Antigravity 更新会替换 `app.asar`，从而移除语言包。以下两种机制会将其恢复：

- **更新桥接。** Antigravity 安装更新时，一个一次性脚本会等待安装程序结束，重新应用语言包，然后重新启动 Antigravity。
- **自动修复**（默认开启）。Windows：计划任务 `\agy-i18n\AutoHeal` 在登录时及每 5 分钟运行一次。macOS：LaunchAgent `com.agy-i18n.autoheal` 在 `app.asar` 变化时及每 5 分钟运行一次。每次运行仅需几毫秒即退出。如果 Antigravity 正在运行，它会等待你退出，绝不会强制结束进程。

**语言包自动更新**（默认开启）。自动修复任务也会检查 GitHub 上是否发布了新版语言包，每 12 小时最多检查一次。发现新版本后会下载、用 GitHub 为该版本公布的 SHA-256 校验，并在下次 Antigravity 关闭时于后台安装，完成后会弹出通知。要关闭此功能，安装时加 `-NoAutoUpdate`（Windows）或 `--no-auto-update`（macOS）。1.4.3 之前的版本不能自动更新，需要手动安装一次 1.4.3 或更高版本。

日志：`%LOCALAPPDATA%\agy-i18n\logs`（Windows），`~/Library/Application Support/agy-i18n/logs`（macOS）。

## 工作原理

- 补丁程序将文件追加到 `app.asar`，并在主入口添加一行 `require`。不移动任何原始字节。
- 会话预加载脚本在页面脚本之前于隔离环境中运行。不使用调试端口，没有常驻进程。语言包本身从不联网，只有上面的更新检查会访问 GitHub。
- 只翻译 Antigravity 自身的页面。内嵌浏览器页面和外部网站不受影响。
- 文本在现有文本节点上原位替换，从不添加或删除节点。切换回英语即可恢复原文。
- 代码、终端、编辑器、聊天消息和对话标题从不翻译。
- 语言选择器复制了设置页面中的原生下拉行，因此字体和样式与应用一致。
- 原生菜单、托盘菜单和对话框通过影子菜单翻译，Antigravity 自身的标签查找仍可正常工作。
- 如果启用了 Electron 的 ASAR 完整性检查，安装会中止。

## 安全

- 使用环境变量 `AGY_I18N=off` 启动 Antigravity，即可完全跳过语言包。
- 语言包内部发生任何错误时，界面都会保持英文，绝不会阻止 Antigravity 启动。
- 使用官方安装程序重新安装 Antigravity 始终可以恢复原始应用。

## 缺失的翻译

Antigravity 新版本会新增文本。报告方法：

1. 打开 Antigravity，访问显示英文文本的页面。
2. 运行 `extract-strings.cmd`或 `node src/extract-strings.js`。
3. 将桌面上生成的 `agy-missing-strings.json` 附加到 [issue](https://github.com/AntigravityLanguagePack/AntigravityLanguagePack/issues/new?template=missing-translation.yml) 中。
4. 附上一张显示未翻译文本的截图。上传前请裁剪或打码个人信息，例如姓名、邮箱、头像、对话标题、文件路径和项目名称。

该工具只读取本地界面缓存和 `app.asar`，不做任何修改。

## 开发

```bash
npm install
npm test                                              # unit tests
ELECTRON_BIN=/path/to/electron node test/e2e/run.js   # end-to-end test in real Electron (needs xvfb)
PWSH=/path/to/pwsh bash test/e2e/ps-test.sh           # Windows install/update/uninstall flow
bash test/e2e/mac-test.sh                             # macOS install/update/uninstall flow
npm run release                                       # build release zips
```

修改 `package.json` 中的 `version` 并推送到 `main`，即可通过 GitHub Actions 发布新版本。

## 限制

- 仅支持桌面应用。暂不支持 Antigravity IDE（VS Code 分支）。
- Antigravity 新版本新增的文本在词典更新前保持英文。

## 许可证

MIT
