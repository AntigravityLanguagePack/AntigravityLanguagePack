<p align="center"><img src="../../assets/logo.svg" width="128" alt="Antigravity Language Pack logo"></p>

# Antigravity 言語パック

[English](../../README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | **日本語** | [한국어](README.ko.md) | [Español](README.es.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Português (Brasil)](README.pt-BR.md) | [Русский](README.ru.md)

Windows および macOS 版 Google Antigravity デスクトップアプリの UI 言語をネイティブに切り替えます。**設定 > 外観 > 表示言語** で言語を選ぶと、再起動なしですぐに反映されます。

非公式のコミュニティプロジェクトです。Google とは関係ありません。

<p align="center"><img src="../../assets/screenshots/ja.png" width="800" alt="日本語表示の Antigravity"></p>

## 対応言語

英語、簡体字中国語、繁体字中国語、日本語、韓国語、スペイン語、フランス語、ドイツ語、ポルトガル語 (ブラジル)、ロシア語、またはシステムの言語に従う。

各言語に 5,400 以上の文字列と、動的テキスト (件数、所要時間、クォータ) 用の 127 個のテンプレートが含まれます。

## インストール

[Releases](https://github.com/AntigravityLanguagePack/AntigravityLanguagePack/releases) から最新のパッケージをダウンロードします。

インストーラーは最初に言語を選択します。上下の矢印キーで選び、Enter で確定します。選んだ言語はインストーラーの表示と Antigravity の表示言語に使われます。

インストールに成功すると、インストーラーは後片付けをします。展開したフォルダーはウィンドウを閉じた後に削除され、同じ場所にある `agy-i18n-*` の zip と古いバージョンのフォルダーも削除されます。残したい場合は `-KeepDownloads` (Windows) または `--keep-downloads` (macOS) を付けて実行してください。

**スターの確認。** インストール ウィンドウでのインストールが終わると、インストーラーがこのプロジェクトに GitHub でスターを付けるか尋ねます。GitHub CLI（`gh`）がインストール済みでサインインしている場合、Enter を押すとあなたの GitHub アカウントでスターを付けます。そうでない場合、Enter で GitHub のページが開きます。`n` でスキップします。確認は 1 回だけで、`-NonInteractive`（Windows）や `--non-interactive`（macOS）を付けた場合は表示されません。

### Windows

1. `agy-i18n-<version>-windows.zip` を展開します。スマート アプリ コントロールが有効な場合は、展開する前に zip を右クリックして [プロパティ] を開き、**許可する** にチェックを入れます。
2. タスクトレイのアイコンも含め、Antigravity を完全に終了します。
3. `install.cmd` を実行します。

### macOS

1. `agy-i18n-<version>-macos.zip` を展開します。
2. Antigravity を終了します。
3. `install.command` を実行します。macOS にブロックされた場合は、右クリックして [開く] を選ぶか、`bash install.command` を実行します。
4. ターミナルによるアプリの変更が阻止されたと macOS に表示された場合は、**システム設定 > プライバシーとセキュリティ > アプリ管理** でターミナルを許可し、もう一度実行します。

### AI エージェントにインストールしてもらう

次の文章を AI コーディング エージェント（Antigravity のエージェントなど）に貼り付けます。エージェントがパッケージをダウンロードして検証し、インストーラーを開きます。言語の選択と Antigravity の終了はご自身で行います。

```text
このコンピューターに Antigravity 言語パック（https://github.com/AntigravityLanguagePack/AntigravityLanguagePack）をインストールしてください:
1. OS を確認してください。対応しているのは Windows と macOS だけです。それ以外の場合は中止して知らせてください。
2. https://api.github.com/repos/AntigravityLanguagePack/AntigravityLanguagePack/releases/latest を読み、agy-i18n-<バージョン>-windows.zip または agy-i18n-<バージョン>-macos.zip を「ダウンロード」フォルダーにダウンロードしてください。
3. ファイルの SHA-256 を計算し、リリース データ内のそのファイルの "digest" フィールドと比較してください。一致しない場合はファイルを削除して中止してください。
4. zip と同じ場所に展開してください。Windows では先に zip に対して Unblock-File を実行してください。
5. インストーラーはここで実行せず、新しいウィンドウで開いてください。Windows: Start-Process "<展開したフォルダー>\install.cmd"。macOS: open "<展開したフォルダー>/install.command"。Antigravity を閉じたり強制終了したりしないでください。インストーラーが私の終了を待ちます。
6. インストーラーのウィンドウで言語を選び、求められたら Antigravity を終了するよう私に伝えてください。最後に、インストーラーが GitHub でプロジェクトにスターを付けるか尋ねます。
```

## アンインストール

- Windows: **[設定] > [アプリ]** で「Antigravity 言語パック」を探し、**[アンインストール]** を選びます。または Win+R を押し、`%LOCALAPPDATA%\agy-i18n\uninstall.cmd` を貼り付けて Enter を押します。
- macOS: ホームフォルダーの「アプリケーション」フォルダーにある **Antigravity 言語パックをアンインストール** をダブルクリックします (Finder で Shift+Command+H を押し、「アプリケーション」を開きます)。またはターミナルで `bash ~/Library/Application\ Support/agy-i18n/uninstall.command` を実行します。

元の `app.asar` はバイト単位で再構築され、SHA-256 で検証されます。

## アップデートと自動修復

Antigravity のアップデートで `app.asar` が置き換えられると、言語パックは削除されます。次の 2 つの仕組みで復元します。

- **アップデート ブリッジ。** Antigravity がアップデートをインストールすると、1 回限りのスクリプトがインストーラーの終了を待ち、言語パックを再適用して Antigravity を再起動します。
- **自動修復** (既定で有効)。Windows: スケジュールされたタスク `\agy-i18n\AutoHeal` がログオン時と 5 分ごとに実行されます。macOS: LaunchAgent `com.agy-i18n.autoheal` が `app.asar` の変更時と 5 分ごとに実行されます。各実行は数ミリ秒で終了します。Antigravity の実行中は終了されるまで待機し、プロセスを強制終了することはありません。

**言語パックの自動更新** (既定で有効)。自動修復のタスクは、GitHub に新しい言語パックが公開されていないかも確認します (最大 12 時間に 1 回)。新しいバージョンはダウンロード後、GitHub がリリースごとに公開している SHA-256 で検証され、次に Antigravity を終了したときにバックグラウンドでインストールされます。完了すると通知が表示されます。無効にするには、インストーラーを `-NoAutoUpdate` (Windows) または `--no-auto-update` (macOS) を付けて実行してください。1.4.3 より前のバージョンは自動更新できないため、1.4.3 以降を一度手動でインストールしてください。

ログ: `%LOCALAPPDATA%\agy-i18n\logs` (Windows)、`~/Library/Application Support/agy-i18n/logs` (macOS)。

## 仕組み

- パッチャーは `app.asar` にファイルを追記し、メインエントリに `require` を 1 行追加します。元のバイトは移動しません。
- セッションのプリロードは、ページのスクリプトより前に分離されたワールドで実行されます。デバッグポートや常駐プロセスは使いません。言語パック自体はネットワークに接続せず、GitHub にアクセスするのは上記の更新確認だけです。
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
2. `extract-strings.cmd` または `node src/extract-strings.js` を実行します。
3. デスクトップに生成された `agy-missing-strings.json` を [issue](https://github.com/AntigravityLanguagePack/AntigravityLanguagePack/issues/new?template=missing-translation.yml) に添付します。
4. 未翻訳のテキストが写っているスクリーンショットを添付します。アップロードする前に、名前、メールアドレス、アイコン、会話のタイトル、ファイルパス、プロジェクト名などの個人情報を切り取るかぼかしてください。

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
- Antigravity の新しいバージョンで追加されたテキストは、辞書が更新されるまで英語のままです。

## ライセンス

MIT
