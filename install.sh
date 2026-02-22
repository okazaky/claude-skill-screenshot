#!/bin/bash
# install.sh
# Claude Code Screenshot スキル インストーラー
#
# Chrome のスクリーンショット撮影スキルを Claude Code にインストールする
# - スキルファイルを ~/.claude/skills/ にコピー
# - スクリプトを ~/.claude/scripts/ にコピー
# - Automator ワークフローを ~/Library/Services/ に生成
# - settings.json にパーミッションを追加

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# 色の定義
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

info()  { echo -e "${BLUE}[INFO]${NC} $1"; }
ok()    { echo -e "${GREEN}[OK]${NC} $1"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; }

# ============================================================
# 前提条件チェック
# ============================================================
check_prerequisites() {
    info "前提条件をチェックしています..."

    local failed=0

    # macOS チェック
    if [[ "$(uname)" != "Darwin" ]]; then
        error "このスクリプトは macOS 専用です"
        exit 1
    fi
    ok "macOS を確認"

    # Python3 チェック
    if ! command -v python3 &>/dev/null; then
        error "Python3 が見つかりません。Homebrew でインストールしてください: brew install python3"
        failed=1
    else
        ok "Python3 を確認: $(python3 --version 2>&1)"
    fi

    # Quartz モジュールチェック
    if ! python3 -c "import Quartz" 2>/dev/null; then
        error "Python Quartz モジュールが見つかりません"
        warn "pyobjc-framework-Quartz をインストールしてください: pip3 install pyobjc-framework-Quartz"
        warn "または Homebrew Python を使用している場合: pip3 install pyobjc"
        failed=1
    else
        ok "Quartz モジュールを確認"
    fi

    # screencapture チェック
    if ! command -v screencapture &>/dev/null; then
        error "screencapture が見つかりません（macOS 標準ツール）"
        failed=1
    else
        ok "screencapture を確認"
    fi

    # Google Chrome チェック
    if [ ! -d "/Applications/Google Chrome.app" ]; then
        warn "Google Chrome が見つかりません。screenshot スキルは Chrome が必要です"
    else
        ok "Google Chrome を確認"
    fi

    # Claude Code ディレクトリチェック
    if [ ! -d "$HOME/.claude" ]; then
        warn "$HOME/.claude が存在しません。Claude Code がインストールされていない可能性があります"
        warn "ディレクトリを作成して続行します"
        mkdir -p "$HOME/.claude"
    fi

    if [ "$failed" -ne 0 ]; then
        error "前提条件を満たしていません。上記のエラーを解決してから再実行してください"
        exit 1
    fi

    echo ""
    ok "前提条件チェック完了"
    echo ""
}

# ============================================================
# スキルファイルのインストール
# ============================================================
install_skills() {
    info "スキルファイルをインストールしています..."

    mkdir -p "$HOME/.claude/skills/screenshot"
    cp "$SCRIPT_DIR/screenshot/skill.md" "$HOME/.claude/skills/screenshot/skill.md"
    ok "screenshot/skill.md をインストール"

    echo ""
}

# ============================================================
# スクリプトのインストール
# ============================================================
install_scripts() {
    info "スクリプトをインストールしています..."

    mkdir -p "$HOME/.claude/scripts"

    cp "$SCRIPT_DIR/screenshot/capture-chrome.sh" "$HOME/.claude/scripts/capture-chrome.sh"
    chmod +x "$HOME/.claude/scripts/capture-chrome.sh"
    ok "capture-chrome.sh をインストール"

    cp "$SCRIPT_DIR/screenshot/grab-latest-download.sh" "$HOME/.claude/scripts/grab-latest-download.sh"
    chmod +x "$HOME/.claude/scripts/grab-latest-download.sh"
    ok "grab-latest-download.sh をインストール"

    # スクリーンショット保存ディレクトリを作成
    mkdir -p "$HOME/.claude/screenshots"
    ok "screenshots ディレクトリを作成"

    echo ""
}

# ============================================================
# Automator ワークフローの生成
# ============================================================
install_automator_workflows() {
    info "Automator ワークフローを生成しています..."

    local services_dir="$HOME/Library/Services"
    mkdir -p "$services_dir"

    # CaptureChrome.workflow
    local capture_workflow="$services_dir/CaptureChrome.workflow"
    if [ -d "$capture_workflow" ]; then
        warn "CaptureChrome.workflow は既に存在します。上書きします"
        rm -rf "$capture_workflow"
    fi

    mkdir -p "$capture_workflow/Contents"
    cat > "$capture_workflow/Contents/Info.plist" << 'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>NSServices</key>
    <array>
        <dict>
            <key>NSMenuItem</key>
            <dict>
                <key>default</key>
                <string>Capture Chrome for Claude Code</string>
            </dict>
            <key>NSMessage</key>
            <string>runWorkflowAsService</string>
        </dict>
    </array>
</dict>
</plist>
PLIST

    cat > "$capture_workflow/Contents/document.wflow" << 'WFLOW'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>AMApplicationBuild</key>
    <string>523</string>
    <key>AMApplicationVersion</key>
    <string>2.10</string>
    <key>AMDocumentVersion</key>
    <string>2</string>
    <key>actions</key>
    <array>
        <dict>
            <key>action</key>
            <dict>
                <key>AMAccepts</key>
                <dict>
                    <key>Container</key>
                    <string>List</string>
                    <key>Optional</key>
                    <true/>
                    <key>Types</key>
                    <array>
                        <string>com.apple.cocoa.string</string>
                    </array>
                </dict>
                <key>AMActionVersion</key>
                <string>2.0.3</string>
                <key>AMApplication</key>
                <array>
                    <string>Automator</string>
                </array>
                <key>AMLargeIconFile</key>
                <string>RunShellScriptAction</string>
                <key>AMParameterProperties</key>
                <dict>
                    <key>COMMAND_STRING</key>
                    <dict/>
                    <key>CheckedForUserDefaultShell</key>
                    <dict/>
                    <key>inputMethod</key>
                    <dict/>
                    <key>shell</key>
                    <dict/>
                    <key>source</key>
                    <dict/>
                </dict>
                <key>AMProvides</key>
                <dict>
                    <key>Container</key>
                    <string>List</string>
                    <key>Types</key>
                    <array>
                        <string>com.apple.cocoa.string</string>
                    </array>
                </dict>
                <key>ActionBundlePath</key>
                <string>/System/Library/Automator/Run Shell Script.action</string>
                <key>ActionName</key>
                <string>Run Shell Script</string>
                <key>ActionParameters</key>
                <dict>
                    <key>COMMAND_STRING</key>
                    <string>"$HOME/.claude/scripts/capture-chrome.sh"</string>
                    <key>CheckedForUserDefaultShell</key>
                    <true/>
                    <key>inputMethod</key>
                    <integer>1</integer>
                    <key>shell</key>
                    <string>/bin/bash</string>
                    <key>source</key>
                    <string></string>
                </dict>
                <key>BundleIdentifier</key>
                <string>com.apple.RunShellScript</string>
                <key>CFBundleVersion</key>
                <string>2.0.3</string>
                <key>CanShowSelectedItemsWhenRun</key>
                <false/>
                <key>CanShowWhenRun</key>
                <true/>
                <key>Category</key>
                <array>
                    <string>AMCategoryUtilities</string>
                </array>
                <key>Class Name</key>
                <string>RunShellScriptAction</string>
                <key>InputUUID</key>
                <string>0A0B0C0D-0E0F-0A0B-0C0D-0E0F0A0B0C0D</string>
                <key>Keywords</key>
                <array>
                    <string>Shell</string>
                    <string>Script</string>
                    <string>Command</string>
                    <string>Run</string>
                </array>
                <key>OutputUUID</key>
                <string>1A1B1C1D-1E1F-1A1B-1C1D-1E1F1A1B1C1D</string>
                <key>UUID</key>
                <string>2A2B2C2D-2E2F-2A2B-2C2D-2E2F2A2B2C2D</string>
                <key>UnlocalizedApplications</key>
                <array>
                    <string>Automator</string>
                </array>
            </dict>
        </dict>
    </array>
    <key>connectors</key>
    <dict/>
    <key>workflowMetaData</key>
    <dict>
        <key>workflowTypeIdentifier</key>
        <string>com.apple.Automator.servicesMenu</string>
    </dict>
</dict>
</plist>
WFLOW
    ok "CaptureChrome.workflow を生成"

    # GrabDownload.workflow
    local grab_workflow="$services_dir/GrabDownload.workflow"
    if [ -d "$grab_workflow" ]; then
        warn "GrabDownload.workflow は既に存在します。上書きします"
        rm -rf "$grab_workflow"
    fi

    mkdir -p "$grab_workflow/Contents"
    cat > "$grab_workflow/Contents/Info.plist" << 'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>NSServices</key>
    <array>
        <dict>
            <key>NSMenuItem</key>
            <dict>
                <key>default</key>
                <string>Grab Download for Claude Code</string>
            </dict>
            <key>NSMessage</key>
            <string>runWorkflowAsService</string>
        </dict>
    </array>
</dict>
</plist>
PLIST

    cat > "$grab_workflow/Contents/document.wflow" << 'WFLOW'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>AMApplicationBuild</key>
    <string>523</string>
    <key>AMApplicationVersion</key>
    <string>2.10</string>
    <key>AMDocumentVersion</key>
    <string>2</string>
    <key>actions</key>
    <array>
        <dict>
            <key>action</key>
            <dict>
                <key>AMAccepts</key>
                <dict>
                    <key>Container</key>
                    <string>List</string>
                    <key>Optional</key>
                    <true/>
                    <key>Types</key>
                    <array>
                        <string>com.apple.cocoa.string</string>
                    </array>
                </dict>
                <key>AMActionVersion</key>
                <string>2.0.3</string>
                <key>AMApplication</key>
                <array>
                    <string>Automator</string>
                </array>
                <key>AMLargeIconFile</key>
                <string>RunShellScriptAction</string>
                <key>AMParameterProperties</key>
                <dict>
                    <key>COMMAND_STRING</key>
                    <dict/>
                    <key>CheckedForUserDefaultShell</key>
                    <dict/>
                    <key>inputMethod</key>
                    <dict/>
                    <key>shell</key>
                    <dict/>
                    <key>source</key>
                    <dict/>
                </dict>
                <key>AMProvides</key>
                <dict>
                    <key>Container</key>
                    <string>List</string>
                    <key>Types</key>
                    <array>
                        <string>com.apple.cocoa.string</string>
                    </array>
                </dict>
                <key>ActionBundlePath</key>
                <string>/System/Library/Automator/Run Shell Script.action</string>
                <key>ActionName</key>
                <string>Run Shell Script</string>
                <key>ActionParameters</key>
                <dict>
                    <key>COMMAND_STRING</key>
                    <string>"$HOME/.claude/scripts/grab-latest-download.sh"</string>
                    <key>CheckedForUserDefaultShell</key>
                    <true/>
                    <key>inputMethod</key>
                    <integer>1</integer>
                    <key>shell</key>
                    <string>/bin/bash</string>
                    <key>source</key>
                    <string></string>
                </dict>
                <key>BundleIdentifier</key>
                <string>com.apple.RunShellScript</string>
                <key>CFBundleVersion</key>
                <string>2.0.3</string>
                <key>CanShowSelectedItemsWhenRun</key>
                <false/>
                <key>CanShowWhenRun</key>
                <true/>
                <key>Category</key>
                <array>
                    <string>AMCategoryUtilities</string>
                </array>
                <key>Class Name</key>
                <string>RunShellScriptAction</string>
                <key>InputUUID</key>
                <string>3A3B3C3D-3E3F-3A3B-3C3D-3E3F3A3B3C3D</string>
                <key>Keywords</key>
                <array>
                    <string>Shell</string>
                    <string>Script</string>
                    <string>Command</string>
                    <string>Run</string>
                </array>
                <key>OutputUUID</key>
                <string>4A4B4C4D-4E4F-4A4B-4C4D-4E4F4A4B4C4D</string>
                <key>UUID</key>
                <string>5A5B5C5D-5E5F-5A5B-5C5D-5E5F5A5B5C5D</string>
                <key>UnlocalizedApplications</key>
                <array>
                    <string>Automator</string>
                </array>
            </dict>
        </dict>
    </array>
    <key>connectors</key>
    <dict/>
    <key>workflowMetaData</key>
    <dict>
        <key>workflowTypeIdentifier</key>
        <string>com.apple.Automator.servicesMenu</string>
    </dict>
</dict>
</plist>
WFLOW
    ok "GrabDownload.workflow を生成"

    echo ""
    info "ショートカットキーの設定方法:"
    echo "  1. システム設定 > キーボード > キーボードショートカット > サービス"
    echo "  2. 「Capture Chrome for Claude Code」に Cmd+Shift+1 を割り当て"
    echo "  3. 「Grab Download for Claude Code」に Cmd+Shift+2 を割り当て"
    echo ""
}

# ============================================================
# settings.json にパーミッションを追加
# ============================================================
configure_permissions() {
    info "settings.json にパーミッションを追加しています..."

    local settings_file="$HOME/.claude/settings.json"

    local capture_pattern="Bash(~/.claude/scripts/capture-chrome.sh)"
    local grab_pattern="Bash(~/.claude/scripts/grab-latest-download.sh)"

    if command -v jq &>/dev/null; then
        if [ ! -f "$settings_file" ]; then
            echo '{}' > "$settings_file"
        fi

        local tmp_file
        tmp_file=$(mktemp)

        jq --arg cap "$capture_pattern" --arg grab "$grab_pattern" '
            .permissions //= {} |
            .permissions.allow //= [] |
            if (.permissions.allow | map(select(. == $cap)) | length) == 0
            then .permissions.allow += [$cap]
            else . end |
            if (.permissions.allow | map(select(. == $grab)) | length) == 0
            then .permissions.allow += [$grab]
            else . end
        ' "$settings_file" > "$tmp_file" && mv "$tmp_file" "$settings_file"

        ok "settings.json にパーミッションを追加しました"
    else
        warn "jq が見つかりません。settings.json を手動で編集してください"
        echo ""
        echo "  以下を $settings_file の permissions.allow 配列に追加:"
        echo ""
        echo "    \"$capture_pattern\""
        echo "    \"$grab_pattern\""
        echo ""
    fi
}

# ============================================================
# メイン処理
# ============================================================
main() {
    echo ""
    echo "========================================="
    echo "  Claude Code Screenshot Skill Installer"
    echo "========================================="
    echo ""

    check_prerequisites
    install_skills
    install_scripts
    install_automator_workflows
    configure_permissions

    echo ""
    echo "========================================="
    ok "インストール完了!"
    echo "========================================="
    echo ""
    echo "インストールされたファイル:"
    echo "  ~/.claude/skills/screenshot/skill.md"
    echo "  ~/.claude/scripts/capture-chrome.sh"
    echo "  ~/.claude/scripts/grab-latest-download.sh"
    echo "  ~/Library/Services/CaptureChrome.workflow"
    echo "  ~/Library/Services/GrabDownload.workflow"
    echo ""
    echo "使い方:"
    echo "  Claude Code で以下のコマンドを使用:"
    echo "    /screenshot       - Chrome の画面をキャプチャ"
    echo "    /screenshot grab  - Downloads の最新画像を取得"
    echo ""
}

main "$@"
