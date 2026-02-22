# Claude Code Screenshot スキル

Google Chrome のアクティブウィンドウをキャプチャし、Claude Code で画面の内容を確認・解説するスキルです。

## 機能

- Chrome のアクティブタブをスクリーンショット撮影
- Downloads フォルダの最新画像を取得（GoFullPage 等の拡張機能と連携）
- Automator ワークフローによるキーボードショートカット対応
- スクリーンショット履歴の自動管理（最新20件保持）

## 使い方

```
/screenshot          # Chrome のアクティブタブをキャプチャして表示
/screenshot grab     # Downloads の最新画像を取得して表示
```

会話中に「画面見て」「スクショ確認して」「今の画面は？」と言うだけでも自動実行されます。

## 前提条件

- **macOS**（Automator, screencapture, osascript を使用）
- **Python 3**
- **pyobjc-framework-Quartz**（`pip3 install pyobjc-framework-Quartz`）
- **Google Chrome**
- **Claude Code**（`~/.claude/` ディレクトリが存在すること）

## インストール方法

### 1. リポジトリのクローン

```bash
git clone https://github.com/okazaky/claude-skill-screenshot.git
cd claude-skill-screenshot
```

### 2. インストールスクリプトの実行

```bash
chmod +x install.sh
./install.sh
```

インストーラーが以下を自動実行します:

- 前提条件のチェック
- スキルファイルを `~/.claude/skills/screenshot/` にコピー
- スクリプトを `~/.claude/scripts/` にコピー（実行権限付与）
- Automator ワークフローを `~/Library/Services/` に生成
- `~/.claude/settings.json` にスクリプト実行パーミッションを追加

### 3. ショートカットキーの設定（任意）

1. **システム設定** > **キーボード** > **キーボードショートカット** > **サービス** を開く
2. 「Capture Chrome for Claude Code」に `Cmd+Shift+1` を割り当て
3. 「Grab Download for Claude Code」に `Cmd+Shift+2` を割り当て

## ファイル構成

```
claude-skill-screenshot/
├── README.md
├── LICENSE
├── .gitignore
├── install.sh
├── uninstall.sh
└── screenshot/
    ├── skill.md                  # スキル定義
    ├── capture-chrome.sh         # Chrome ウィンドウキャプチャ
    └── grab-latest-download.sh   # Downloads 最新画像取得
```

## インストールされるファイル

| ファイル | インストール先 |
|----------|---------------|
| `skill.md` | `~/.claude/skills/screenshot/skill.md` |
| `capture-chrome.sh` | `~/.claude/scripts/capture-chrome.sh` |
| `grab-latest-download.sh` | `~/.claude/scripts/grab-latest-download.sh` |
| CaptureChrome.workflow | `~/Library/Services/CaptureChrome.workflow` |
| GrabDownload.workflow | `~/Library/Services/GrabDownload.workflow` |

## アンインストール方法

```bash
chmod +x uninstall.sh
./uninstall.sh
```

## 関連プロジェクト

- [claude-skill-sanitize-log](https://github.com/okazaky/claude-skill-sanitize-log) - 会話ログのサニタイズスキル

## ライセンス

MIT License - 詳細は [LICENSE](LICENSE) を参照してください。
