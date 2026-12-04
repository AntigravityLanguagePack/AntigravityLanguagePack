<p align="center"><img src="assets/logo.svg" width="128" alt="Antigravity Language Pack logo"></p>

# Antigravity Language Pack

**English** | [简体中文](docs/readme/README.zh-CN.md) | [繁體中文](docs/readme/README.zh-TW.md) | [日本語](docs/readme/README.ja.md) | [한국어](docs/readme/README.ko.md) | [Español](docs/readme/README.es.md) | [Français](docs/readme/README.fr.md) | [Deutsch](docs/readme/README.de.md) | [Português (Brasil)](docs/readme/README.pt-BR.md) | [Русский](docs/readme/README.ru.md)

Native UI language switching for the Google Antigravity desktop app on Windows and macOS. Pick a language in **Settings > Appearance > Display Language**. The change applies immediately, without a restart.

Unofficial community project. Not affiliated with Google.

<p align="center"><img src="assets/screenshots/en.png" width="800" alt="Antigravity in English"></p>

## Languages

English, Simplified Chinese, Traditional Chinese, Japanese, Korean, Spanish, French, German, Portuguese (Brazil), Russian, or follow the system language.

Each language has 5,400+ strings and 127 templates for dynamic text (counts, durations, quotas).

## Install

Download the latest package from [Releases](https://github.com/AntigravityLanguagePack/AntigravityLanguagePack/releases).

The installer first asks for a language: choose it with the Up/Down arrow keys and press Enter. It is used for the installer and as Antigravity's display language.

When the install succeeds, the installer cleans up after itself: the unzipped folder is deleted once its window closes, and `agy-i18n-*` zips and older unzipped versions next to it are deleted too. Add `-KeepDownloads` (Windows) or `--keep-downloads` (macOS) to keep them.

**Star prompt.** At the end of an install in the installer window, the installer offers to star this project on GitHub. If the GitHub CLI (`gh`) is installed and signed in, pressing Enter stars the repository with your GitHub account; otherwise Enter opens the GitHub page. Press `n` to skip. It asks only once, and never with `-NonInteractive` (Windows) or `--non-interactive` (macOS).

### Windows

1. Unzip `agy-i18n-<version>-windows.zip`. If Smart App Control is on, right-click the zip, open Properties, and check **Unblock** before unzipping.
2. Quit Antigravity completely, including the tray icon.
3. Run `install.cmd`.

### macOS

1. Unzip `agy-i18n-<version>-macos.zip`.
2. Quit Antigravity.
3. Run `install.command`. If macOS blocks it, right-click and choose Open, or run `bash install.command`.
4. If macOS reports that Terminal was prevented from modifying apps, allow Terminal in **System Settings > Privacy & Security > App Management** and run it again.

### Install with an AI agent

Paste this into an AI coding agent (for example the Antigravity agent). It downloads and verifies the package and opens the installer; you choose the language and quit Antigravity yourself.

```text
Install the Antigravity Language Pack (https://github.com/AntigravityLanguagePack/AntigravityLanguagePack) on this computer:
1. Check the operating system. Only Windows and macOS are supported; on anything else, stop and tell me.
2. Read https://api.github.com/repos/AntigravityLanguagePack/AntigravityLanguagePack/releases/latest and download agy-i18n-<version>-windows.zip or agy-i18n-<version>-macos.zip into my Downloads folder.
3. Compute the file's SHA-256 and compare it with the "digest" field of that asset in the release data. If they differ, delete the file and stop.
4. Unzip it next to the zip. On Windows, run Unblock-File on the zip first.
5. Open the installer in a new window instead of running it here. Windows: Start-Process "<unzipped folder>\install.cmd". macOS: open "<unzipped folder>/install.command". Do not close or kill Antigravity; the installer waits for me to quit it.
6. Tell me to choose my language in the installer window and to quit Antigravity when it asks. At the end, the installer asks whether to star the project on GitHub.
```

## Uninstall

- Windows: open **Settings > Apps**, find "Antigravity Language Pack", and choose **Uninstall**. Or press Win+R, paste `%LOCALAPPDATA%\agy-i18n\uninstall.cmd`, and press Enter.
- macOS: double-click **Uninstall Antigravity Language Pack** in the Applications folder of your home folder (in Finder, press Shift+Command+H and open Applications). Or run `bash ~/Library/Application\ Support/agy-i18n/uninstall.command` in Terminal.

The original `app.asar` is rebuilt byte for byte and verified with SHA-256.

## Updates and auto-heal

Antigravity updates replace `app.asar`, which removes the language pack. Two mechanisms restore it:

- **Update bridge.** When Antigravity installs an update, a one-shot script waits for the installer, re-applies the pack, and relaunches Antigravity.
- **Auto-heal** (on by default). Windows: a scheduled task `\agy-i18n\AutoHeal` runs at logon and every 5 minutes. macOS: a LaunchAgent `com.agy-i18n.autoheal` runs when `app.asar` changes and every 5 minutes. Each run takes milliseconds and exits. If Antigravity is running, it waits for you to quit; it never kills the process.

**Language pack updates** (on by default). The auto-heal task also checks GitHub for a new language pack release, at most once every 12 hours. A new version is downloaded, checked against the SHA-256 checksum GitHub publishes for the release, and installed in the background the next time Antigravity is closed; a notification tells you when it is done. To turn this off, run the installer with `-NoAutoUpdate` (Windows) or `--no-auto-update` (macOS). Versions before 1.4.3 cannot update themselves, so install 1.4.3 or later manually once.

Logs: `%LOCALAPPDATA%\agy-i18n\logs` (Windows), `~/Library/Application Support/agy-i18n/logs` (macOS).

## How it works

- The patcher appends files to `app.asar` and adds one `require` line to the main entry. No original bytes are moved.
- A session preload runs in an isolated world before page scripts. No debugging port and no resident process. The pack itself never goes online; only the update check above contacts GitHub.
- Only Antigravity's own pages are translated. Embedded browser pages and external sites are ignored.
- Text is replaced in place on existing text nodes; nodes are never added or removed. Switching back to English restores the original text.
- Code, terminals, editors, chat messages, and conversation titles are never translated.
- The language picker clones a native dropdown row from the Settings page, so it matches the app's fonts and styling.
- Native menus, tray menus, and dialogs are translated through shadow menus, so Antigravity's own label lookups keep working.
- Installation stops if Electron's ASAR integrity check is enabled.

## Safety

- Start Antigravity with the environment variable `AGY_I18N=off` to skip the language pack entirely.
- Any error inside the pack leaves the UI in English; it never prevents Antigravity from starting.
- Reinstalling Antigravity from the official installer always restores the original app.

## Missing translations

New Antigravity versions add new text. To report it:

1. Open Antigravity and visit the pages that show English text.
2. Run `extract-strings.cmd` or `node src/extract-strings.js`.
3. Attach the generated `agy-missing-strings.json` from your desktop to [an issue](https://github.com/AntigravityLanguagePack/AntigravityLanguagePack/issues/new?template=missing-translation.yml).
4. Add a screenshot of the untranslated text. Before uploading, crop or blur personal information such as your name, email address, avatar, conversation titles, file paths, and project names.

The tool reads the local UI cache and `app.asar` only and changes nothing.

## Development

```bash
npm install
npm test                                              # unit tests
ELECTRON_BIN=/path/to/electron node test/e2e/run.js   # end-to-end test in real Electron (needs xvfb)
PWSH=/path/to/pwsh bash test/e2e/ps-test.sh           # Windows install/update/uninstall flow
bash test/e2e/mac-test.sh                             # macOS install/update/uninstall flow
npm run release                                       # build release zips
```

Bumping `version` in `package.json` and pushing to `main` publishes a release through GitHub Actions.

## Limitations

- Desktop app only. The Antigravity IDE (VS Code fork) is not supported yet.
- Text added in new Antigravity versions stays in English until the dictionary is updated.

## License

MIT
