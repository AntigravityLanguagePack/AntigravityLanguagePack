<p align="center"><img src="assets/logo.svg" width="128" alt="Antigravity Language Pack logo"></p>

# Antigravity 言語パック

[English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | **日本語** | [한국어](README.ko.md) | [Español](README.es.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Português (Brasil)](README.pt-BR.md) | [Русский](README.ru.md)

Windows および macOS 版 Google Antigravity デスクトップアプリの UI 言語をネイティブに切り替えます。**設定 > 外観 > 表示言語** で言語を選ぶと、再起動なしですぐに反映されます。

非公式のコミュニティプロジェクトです。Google とは関係ありません。

## 対応言語

英語、簡体字中国語、繁体字中国語、日本語、韓国語、スペイン語、フランス語、ドイツ語、ポルトガル語 (ブラジル)、ロシア語、またはシステムの言語に従う。

各言語に 4,200 以上の文字列と、動的テキスト (件数、所要時間、クォータ) 用の 127 個のテンプレートが含まれます。

## インストール

[Releases](https://github.com/Lucas0623z/AntigravityLanguagePack/releases) から最新のパッケージをダウンロードします。

### Windows

1. `agy-i18n-<version>-windows.zip` を展開します。スマート アプリ コントロールが有効な場合は、展開する前に zip を右クリックして [プロパティ] を開き、**許可する** にチェックを入れます。
2. タスクトレイのアイコンも含め、Antigravity を完全に終了します。
3. `安装.cmd` (インストール) を実行します。

Node.js や管理者権限は不要です。

`scripts\install.ps1` のオプション:

| オプション | 説明 |
|---|---|
| `-Locale <code>` | 初期言語: `zh-CN`、`zh-TW`、`ja`、`ko`、`es`、`fr`、`de`、`pt-BR`、`ru`、`en`、`system`。既定値は `zh-CN`。 |
| `-AppDir <path>` | Antigravity のインストール フォルダー (既定の場所以外の場合)。 |
| `-NoAutoHeal` | 自動修復タスクを登録しません。 |
| `-NonInteractive` | 確認のプロンプトを表示しません。 |

### macOS

1. `agy-i18n-<version>-macos.zip` を展開します。
2. Antigravity を終了します。
3. `安装.command` (インストール) を実行します。macOS にブロックされた場合は、右クリックして [開く] を選ぶか、`bash 安装.command` を実行します。
4. ターミナルによるアプリの変更が阻止されたと macOS に表示された場合は、**システム設定 > プライバシーとセキュリティ > アプリ管理** でターミナルを許可し、もう一度実行します。

アプリの再署名は行いません。Google の署名はそのまま残り、アンインストール後は完全に有効な状態に戻ります。

## アンインストール

- Windows: `%LOCALAPPDATA%\agy-i18n\卸载.cmd` (アンインストール) を実行します。
- macOS: `~/Library/Application Support/agy-i18n/卸载.command` (アンインストール) を実行します。

元の `app.asar` はバイト単位で再構築され、SHA-256 で検証されます。

## アップデートと自動修復

Antigravity のアップデートで `app.asar` が置き換えられると、言語パックは削除されます。次の 2 つの仕組みで復元します。

- **アップデート ブリッジ。** Antigravity がアップデートをインストールすると、1 回限りのスクリプトがインストーラーの終了を待ち、言語パックを再適用して Antigravity を再起動します。
- **自動修復** (既定で有効)。Windows: スケジュールされたタスク `\agy-i18n\AutoHeal` がログオン時と 5 分ごとに実行されます。macOS: LaunchAgent `com.agy-i18n.autoheal` が `app.asar` の変更時と 5 分ごとに実行されます。各実行は数ミリ秒で終了します。Antigravity の実行中は終了されるまで待機し、プロセスを強制終了することはありません。

ログ: `%LOCALAPPDATA%\agy-i18n\logs` (Windows)、`~/Library/Application Support/agy-i18n/logs` (macOS)。

## 仕組み

- パッチャーは `app.asar` にファイルを追記し、メインエントリに `require` を 1 行追加します。元のバイトは移動しません。
- セッションのプリロードは、ページのスクリプトより前に分離されたワールドで実行されます。デバッグポート、常駐プロセス、ネットワークアクセスは一切使用しません。
- 翻訳対象は Antigravity 自身のページのみです。埋め込みブラウザーのページや外部サイトは対象外です。
- テキストは既存のテキストノード上でその場で置き換えられ、ノードの追加や削除は行いません。英語に戻すと元のテキストが復元されます。
- コード、ターミナル、エディター、チャットメッセージ、会話タイトルは翻訳しません。
- 言語ピッカーは設定ページのネイティブなドロップダウン行を複製しているため、アプリのフォントやスタイルと一致します。
- ネイティブメニュー、トレイメニュー、ダイアログはシャドウメニューを通じて翻訳されるため、Antigravity 自身のラベル参照はそのまま機能します。
- Electron の ASAR 整合性チェックが有効な場合、インストールは中止されます。

## 安全性

- 環境変数 `AGY_I18N=off` を指定して Antigravity を起動すると、言語パックを完全にスキップできます。
- 言語パック内でエラーが発生しても UI は英語のまま表示され、Antigravity の起動を妨げることはありません。
- 公式インストーラーで Antigravity を再インストールすれば、常に元のアプリに戻ります。

## 未翻訳のテキスト

Antigravity の新しいバージョンではテキストが追加されます。報告するには:

1. Antigravity を開き、英語のテキストが表示されるページを開きます。
2. `提取未翻译文案.cmd` (未翻訳テキストの抽出、Windows) または `node src/extract-strings.js` を実行します。
3. デスクトップに生成された `agy-missing-strings.json` を issue に添付します。

このツールはローカルの UI キャッシュと `app.asar` を読み取るだけで、何も変更しません。

## 開発

```bash
npm install
npm test                                              # unit tests
ELECTRON_BIN=/path/to/electron node test/e2e/run.js   # end-to-end test in real Electron (needs xvfb)
PWSH=/path/to/pwsh bash test/e2e/ps-test.sh           # Windows install/update/uninstall flow
bash test/e2e/mac-test.sh                             # macOS install/update/uninstall flow
npm run release                                       # build release zips
```

`package.json` の `version` を上げて `main` にプッシュすると、GitHub Actions によってリリースが公開されます。

## 制限事項

- デスクトップアプリのみ対応しています。Antigravity IDE (VS Code のフォーク) にはまだ対応していません。
- macOS 版は実機の Mac でテストされていません。
- Antigravity の新しいバージョンで追加されたテキストは、辞書が更新されるまで英語のままです。

## ライセンス

MIT
