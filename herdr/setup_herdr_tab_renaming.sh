#!/usr/bin/env bash
# Universal installer for herdr auto-rename tabs - supports zsh and fish
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${HOME}/.config"
HERDR_DIR="${CONFIG_DIR}/herdr"
FISH_CONF_DIR="${CONFIG_DIR}/fish/conf.d"
ZSH_DIR="${CONFIG_DIR}/zsh"
SHELL_DIR="${CONFIG_DIR}/shell"

echo "📦 Installing herdr auto-rename tabs..."

# Check dependencies
missing_deps=()
for cmd in herdr socat jq; do
    if ! command -v "$cmd" &>/dev/null; then
        missing_deps+=("$cmd")
    fi
done

if [ ${#missing_deps[@]} -gt 0 ]; then
    echo "❌ Missing dependencies: ${missing_deps[*]}"
    echo ""
    echo "Install them with:"
    echo "  Ubuntu/Debian: sudo apt install ${missing_deps[*]}"
    echo "  macOS:         brew install ${missing_deps[*]}"
    exit 1
fi

echo "✅ Dependencies found: herdr, socat, jq"

# Create directories
mkdir -p "$HERDR_DIR"

# Copy script
if [ -f "$SCRIPT_DIR/auto_rename_tabs_event_driven.sh" ]; then
    cp "$SCRIPT_DIR/auto_rename_tabs_event_driven.sh" "$HERDR_DIR/"
    chmod +x "$HERDR_DIR/auto_rename_tabs_event_driven.sh"
    echo "✅ Copied auto_rename_tabs_event_driven.sh"
else
    echo "❌ Script not found: $SCRIPT_DIR/auto_rename_tabs_event_driven.sh"
    exit 1
fi

# Detect shell and update config
if command -v fish &>/dev/null; then
    read -p "Setup for fish shell? (y/n) " -n 1 -r fish_reply
    echo
    if [[ $fish_reply =~ ^[Yy]$ ]]; then
        mkdir -p "$FISH_CONF_DIR"
        if ! grep -q "auto_rename_tabs.*event" "$FISH_CONF_DIR/30-tool.fish" 2>/dev/null; then
            cat >> "$FISH_CONF_DIR/30-tool.fish" <<'EOF'

# Start herdr auto-rename tabs daemon (event-driven)
if type -q herdr
    pgrep -f 'bash.*auto_rename_tabs.*event' >/dev/null 2>&1 || \
        bash ~/.config/herdr/auto_rename_tabs_event_driven.sh >/dev/null 2>&1 &
end
EOF
            echo "✅ Updated fish config: $FISH_CONF_DIR/30-tool.fish"
        else
            echo "⏭️  Fish config already has auto-rename (skipping)"
        fi
    fi
fi

if command -v zsh &>/dev/null; then
    read -p "Setup for zsh shell? (y/n) " -n 1 -r zsh_reply
    echo
    if [[ $zsh_reply =~ ^[Yy]$ ]]; then
        # Try to detect zsh config location
        ZSH_RC=""
        if [ -f "$ZSH_DIR/.zshrc" ]; then
            ZSH_RC="$ZSH_DIR/.zshrc"
        elif [ -f "$HOME/.zshrc" ]; then
            ZSH_RC="$HOME/.zshrc"
        fi

        if [ -n "$ZSH_RC" ]; then
            if ! grep -q "auto_rename_tabs.*event" "$ZSH_RC" 2>/dev/null; then
                cat >> "$ZSH_RC" <<'EOF'

# Start herdr auto-rename tabs daemon (event-driven)
if command -v herdr &>/dev/null; then
    pgrep -f 'bash.*auto_rename_tabs.*event' >/dev/null 2>&1 || \
        bash ~/.config/herdr/auto_rename_tabs_event_driven.sh >/dev/null 2>&1 &
fi
EOF
                echo "✅ Updated zsh config: $ZSH_RC"
            else
                echo "⏭️  Zsh config already has auto-rename (skipping)"
            fi
        else
            echo "⚠️  Could not find zsh config file"
            echo "   Add this to your .zshrc manually:"
            cat <<'EOF'

# Start herdr auto-rename tabs daemon (event-driven)
if command -v herdr &>/dev/null; then
    pgrep -f 'bash.*auto_rename_tabs.*event' >/dev/null 2>&1 || \
        bash ~/.config/herdr/auto_rename_tabs_event_driven.sh >/dev/null 2>&1 &
fi
EOF
        fi
    fi
fi

# Create systemd service option
if [ -d ~/.config/systemd/user ] || mkdir -p ~/.config/systemd/user 2>/dev/null; then
    read -p "Create systemd user service? (y/n) " -n 1 -r systemd_reply
    echo
    if [[ $systemd_reply =~ ^[Yy]$ ]]; then
        cat > ~/.config/systemd/user/herdr-auto-rename-tabs.service <<'EOF'
[Unit]
Description=Herdr Auto-Rename Tabs
After=multi-user.target

[Service]
Type=simple
ExecStart=bash %h/.config/herdr/auto_rename_tabs_event_driven.sh
Restart=on-failure
RestartSec=10

[Install]
WantedBy=default.target
EOF
        systemctl --user daemon-reload 2>/dev/null || true
        systemctl --user enable herdr-auto-rename-tabs.service 2>/dev/null || true
        echo "✅ Created and enabled systemd service"
    fi
fi

echo ""
echo "🎉 Installation complete!"
echo ""
echo "Start the daemon:"
echo "  Option 1: bash ~/.config/herdr/auto_rename_tabs_event_driven.sh &"
echo "  Option 2: systemctl --user start herdr-auto-rename-tabs.service"
echo "  Option 3: Restart your shell (loads automatically)"
echo ""
echo "Verify:"
echo "  herdr tab list | jq '.result.tabs[] | {number, label}'"
