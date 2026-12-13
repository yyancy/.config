# Herdr auto-rename tabs - POSIX compatible startup code
# Source this in your shell rc file (bash, zsh, etc)

# Start herdr auto-rename tabs daemon (event-driven)
if command -v herdr >/dev/null 2>&1; then
    pgrep -f 'bash.*auto_rename_tabs.*event' >/dev/null 2>&1 || \
        bash ~/.config/herdr/auto_rename_tabs_event_driven.sh >/dev/null 2>&1 &
fi
