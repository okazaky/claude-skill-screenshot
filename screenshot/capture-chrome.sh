#!/bin/bash
# capture-chrome.sh
# Chrome のアクティブウィンドウ（最前面）をキャプチャして Claude Code から読める場所に保存する
#
# 使い方:
#   ~/.claude/scripts/capture-chrome.sh
#   macOS Shortcuts / Automator のキーボードショートカットにバインドして使用
#
# Claude Code での参照:
#   「画面を見て」「スクリーンショットを確認して」と入力すれば
#   ~/.claude/screenshots/latest.png を読み取る

set -euo pipefail

SAVE_DIR="$HOME/.claude/screenshots"
mkdir -p "$SAVE_DIR"

TIMESTAMP=$(date +%Y%m%d_%H%M%S)
SAVE_PATH="${SAVE_DIR}/chrome_${TIMESTAMP}.png"
LATEST_PATH="${SAVE_DIR}/latest.png"

# Step 1: Chrome を最前面に持ってくる（アクティブなタブが描画されるようにする）
osascript -e 'tell application "Google Chrome" to activate' 2>/dev/null || true
sleep 0.3

# Step 2: Chrome のアクティブウィンドウの CGWindowID を正確に取得
# AppleScript で Chrome のフロントウィンドウの bounds を取得し、
# Quartz の CGWindowList と照合して正しいウィンドウを特定する
WINDOW_ID=$(python3 -c "
import Quartz
import subprocess
import json

# AppleScript で Chrome のフロントウィンドウの index と bounds を取得
script = '''
tell application \"Google Chrome\"
    set frontWin to front window
    set winBounds to bounds of frontWin
    set winTitle to title of frontWin
end tell
return (item 1 of winBounds as text) & \",\" & (item 2 of winBounds as text) & \",\" & (item 3 of winBounds as text) & \",\" & (item 4 of winBounds as text) & \"|\" & winTitle
'''
result = subprocess.run(['osascript', '-e', script], capture_output=True, text=True)
front_info = result.stdout.strip()

if '|' in front_info:
    bounds_str, front_title = front_info.split('|', 1)
    bx, by, bx2, by2 = [int(x) for x in bounds_str.split(',')]
    front_width = bx2 - bx
    front_height = by2 - by
else:
    front_title = ''
    bx, by, front_width, front_height = 0, 0, 0, 0

# Quartz で全ウィンドウ一覧を取得（前面順）
windows = Quartz.CGWindowListCopyWindowInfo(
    Quartz.kCGWindowListOptionOnScreenOnly | Quartz.kCGWindowListExcludeDesktopElements,
    Quartz.kCGNullWindowID
)

best_id = None

for w in windows:
    owner = w.get('kCGWindowOwnerName', '')
    layer = int(w.get('kCGWindowLayer', -1))
    if owner != 'Google Chrome' or layer != 0:
        continue

    # ウィンドウの位置とサイズで照合
    bounds = w.get('kCGWindowBounds', {})
    wx = int(bounds.get('X', 0))
    wy = int(bounds.get('Y', 0))
    ww = int(bounds.get('Width', 0))
    wh = int(bounds.get('Height', 0))

    # タイトルでの照合を優先
    win_title = w.get('kCGWindowName', '')
    if front_title and win_title and front_title in win_title:
        print(int(w['kCGWindowNumber']))
        break

    # bounds での照合（AppleScript bounds と Quartz bounds は座標系が異なる場合がある）
    # 幅と高さが近いものを候補にする
    if abs(ww - front_width) < 10 and abs(wh - front_height) < 10:
        if best_id is None:
            best_id = int(w['kCGWindowNumber'])
else:
    # タイトルで見つからなかった場合は bounds マッチ、それもなければ先頭
    if best_id:
        print(best_id)
    else:
        # フォールバック: 最前面の Chrome ウィンドウ（CGWindowList は前面順）
        for w in windows:
            owner = w.get('kCGWindowOwnerName', '')
            layer = int(w.get('kCGWindowLayer', -1))
            if owner == 'Google Chrome' and layer == 0:
                print(int(w['kCGWindowNumber']))
                break
" 2>/dev/null || echo "")

if [ -n "$WINDOW_ID" ]; then
    # Chrome ウィンドウだけをキャプチャ（-x: シャッター音なし, -o: 影なし）
    screencapture -l "$WINDOW_ID" -x -o "$SAVE_PATH"
else
    # Chrome が見つからない場合はメイン画面全体をキャプチャ
    screencapture -x -m "$SAVE_PATH"
fi

# latest.png を更新
cp "$SAVE_PATH" "$LATEST_PATH"

# macOS 通知
osascript -e "display notification \"Captured\" with title \"Chrome Screenshot\" subtitle \"Claude Code ready\"" 2>/dev/null || true

# 古いファイルを削除（最新20件だけ保持）
ls -t "${SAVE_DIR}"/chrome_*.png 2>/dev/null | tail -n +21 | xargs rm -f 2>/dev/null || true

echo "$SAVE_PATH"
