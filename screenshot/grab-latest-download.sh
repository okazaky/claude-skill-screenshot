#!/bin/bash
# grab-latest-download.sh
# Downloads フォルダの最新画像を Claude Code 用にコピーする
#
# GoFullPage でスクリーンショットを撮った後にこのスクリプトを実行すると、
# Downloads の最新画像が ~/.claude/screenshots/latest.png にコピーされる
#
# 使い方:
#   ~/.claude/scripts/grab-latest-download.sh
#   ショートカットキー: Cmd+Shift+2（Automator 経由）

set -uo pipefail

WATCH_DIR="$HOME/Downloads"
SAVE_DIR="$HOME/.claude/screenshots"
LATEST_PATH="${SAVE_DIR}/latest.png"

mkdir -p "$SAVE_DIR"

# 最新の画像ファイルを取得（更新日時順、スペース含むファイル名に対応）
LATEST_FILE=$(find "$WATCH_DIR" -maxdepth 1 -type f \( -iname "*.png" -o -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.webp" \) -print0 2>/dev/null | xargs -0 ls -t 2>/dev/null | head -1)

if [ -z "$LATEST_FILE" ]; then
    osascript -e 'display notification "Downloads に画像ファイルが見つかりません" with title "Grab Failed"' 2>/dev/null || true
    echo "No image files found in Downloads"
    exit 1
fi

BASENAME=$(basename "$LATEST_FILE")
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
DEST="${SAVE_DIR}/dl_${TIMESTAMP}.png"

cp "$LATEST_FILE" "$DEST"
cp "$LATEST_FILE" "$LATEST_PATH"

# 古いファイルを削除（最新30件保持）
ls -t "${SAVE_DIR}"/dl_* 2>/dev/null | tail -n +31 | xargs rm -f 2>/dev/null || true

osascript -e "display notification \"${BASENAME}\" with title \"Screenshot Grabbed\" subtitle \"Claude Code で参照可能\"" 2>/dev/null || true

echo "$DEST"
