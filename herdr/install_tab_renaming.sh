#!/usr/bin/env bash
# One-line installer for herdr auto-rename tabs
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${HOME}/.config"
HERDR_DIR="${CONFIG_DIR}/herdr"
FISH_CONF_DIR="${CONFIG_DIR}/fish/conf.d"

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
mkdir -p "$HERDR_DIR" "$FISH_CONF_DIR"

# Copy script
if [ -f "$SCRIPT_DIR/auto_rename_tabs_event_driven.sh" ]; then
    cp "$SCRIPT_DIR/auto_rename_tabs_event_driven.sh" "$HERDR_DIR/"
    chmod +x "$HERDR_DIR/auto_rename_tabs_event_driven.sh"
    echo "✅ Copied auto_rename_tabs_event_driven.sh"
else
    echo "❌ Script not found: $SCRIPT_DIR/auto_rename_tabs_event_driven.sh"
    exit 1
fi

# Update fish config if using fish
if command -v fish &>/dev/null; then
    # Check if already has the auto-rename code
    if ! grep -q "auto_rename_tabs.*event" "$FISH_CONF_DIR"/30-tool.fish 2>/dev/null; then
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

# Create systemd service option
if [ -d ~/.config/systemd/user ]; then
    read -p "Create systemd user service? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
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
        systemctl --user daemon-reload
        systemctl --user enable herdr-auto-rename-tabs.service
        echo "✅ Created and enabled systemd service"
    fi
fi

echo ""
echo "🎉 Installation complete!"
echo ""
echo "Start the daemon:"
echo "  Option 1: bash ~/.config/herdr/auto_rename_tabs_event_driven.sh &"
echo "  Option 2: systemctl --user start herdr-auto-rename-tabs.service"
echo "  Option 3: Restart fish shell (loads automatically)"
echo ""
echo "Verify:"
echo "  herdr tab list | jq '.result.tabs[] | {number, label}'"
