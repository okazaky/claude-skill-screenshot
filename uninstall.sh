#!/bin/bash
# uninstall.sh
# Claude Code Screenshot スキル アンインストーラー

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

info()  { echo -e "${BLUE}[INFO]${NC} $1"; }
ok()    { echo -e "${GREEN}[OK]${NC} $1"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $1"; }

echo ""
echo "========================================="
echo "  Claude Code Screenshot Skill Uninstaller"
echo "========================================="
echo ""

# スキルファイルの削除
info "スキルファイルを削除しています..."

if [ -d "$HOME/.claude/skills/screenshot" ]; then
    rm -rf "$HOME/.claude/skills/screenshot"
    ok "screenshot スキルを削除"
else
    warn "screenshot スキルが見つかりません（スキップ）"
fi

# スクリプトの削除
info "スクリプトを削除しています..."

for script in capture-chrome.sh grab-latest-download.sh; do
    if [ -f "$HOME/.claude/scripts/$script" ]; then
        rm -f "$HOME/.claude/scripts/$script"
        ok "$script を削除"
    else
        warn "$script が見つかりません（スキップ）"
    fi
done

# Automator ワークフローの削除
info "Automator ワークフローを削除しています..."

for workflow in CaptureChrome.workflow GrabDownload.workflow; do
    if [ -d "$HOME/Library/Services/$workflow" ]; then
        rm -rf "$HOME/Library/Services/$workflow"
        ok "$workflow を削除"
    else
        warn "$workflow が見つかりません（スキップ）"
    fi
done

# settings.json からパーミッションを削除
info "settings.json からパーミッションを削除しています..."

local_settings="$HOME/.claude/settings.json"
capture_pattern="Bash(~/.claude/scripts/capture-chrome.sh)"
grab_pattern="Bash(~/.claude/scripts/grab-latest-download.sh)"

if [ -f "$local_settings" ] && command -v jq &>/dev/null; then
    tmp_file=$(mktemp)
    jq --arg cap "$capture_pattern" --arg grab "$grab_pattern" '
        if .permissions?.allow? then
            .permissions.allow = [.permissions.allow[] | select(. != $cap and . != $grab)]
        else . end
    ' "$local_settings" > "$tmp_file" && mv "$tmp_file" "$local_settings"
    ok "settings.json からパーミッションを削除"
else
    if [ ! -f "$local_settings" ]; then
        warn "settings.json が見つかりません（スキップ）"
    else
        warn "jq が見つかりません。settings.json から以下を手動で削除してください:"
        echo "  - $capture_pattern"
        echo "  - $grab_pattern"
    fi
fi

echo ""
echo "========================================="
ok "アンインストール完了!"
echo "========================================="
echo ""
echo "注意: ~/.claude/screenshots/ ディレクトリは保持されています。"
echo "削除する場合は手動で実行してください: rm -rf ~/.claude/screenshots"
echo ""
