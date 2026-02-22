---
name: screenshot
description: Chrome の現在の画面をキャプチャして確認する。「画面見て」「スクショ」「screenshot」と言われた時に使用。
---

## /screenshot コマンド

Chrome のアクティブウィンドウをキャプチャし、その内容を確認・解説します。

### 使い方

```
/screenshot          # Chrome のアクティブタブをキャプチャして表示
/screenshot grab     # Downloads の最新画像を取得して表示（GoFullPage 用）
```

または会話中に「画面見て」「スクショ確認して」「今の画面は？」と言われた時に自動で実行。

### 実行手順

#### モード 1: Chrome ウィンドウキャプチャ（デフォルト）

1. Bash で `~/.claude/scripts/capture-chrome.sh` を実行
2. Read ツールで `~/.claude/screenshots/latest.png` を読み込む
3. 画面の内容をユーザーに解説する

```bash
~/.claude/scripts/capture-chrome.sh
```

#### モード 2: Downloads から取得（`grab` 引数付き）

GoFullPage 等でフルページスクリーンショットをダウンロードした後に使用。

1. Bash で `~/.claude/scripts/grab-latest-download.sh` を実行
2. Read ツールで `~/.claude/screenshots/latest.png` を読み込む
3. 画面の内容をユーザーに解説する

```bash
~/.claude/scripts/grab-latest-download.sh
```

### 重要

- **必ずスクリプトを実行してから** latest.png を読むこと。古いキャプチャを読まない
- キャプチャ実行時、Chrome が最前面に切り替わる（0.3秒後にキャプチャ）
- スクリーンショットは `~/.claude/screenshots/` に履歴保存される（最新20件）
- 画面の解説は簡潔に。ユーザーが何を見たいか聞かれた場合は詳細に説明する

### ショートカットキー（Automator 経由）

ユーザーは以下のショートカットでも手動キャプチャ可能:
- `Cmd+Shift+1`: Chrome ウィンドウキャプチャ
- `Cmd+Shift+2`: Downloads の最新画像を取得
