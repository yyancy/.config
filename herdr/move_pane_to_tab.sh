#!/usr/bin/env bash
# Move current pane to tab number N — analogous to tmux-tilish alt+shift+N
# Usage: move_pane_to_tab.sh <N>
# Bound to alt+shift+1..9 in herdr/config.toml

set -euo pipefail

N=${1:?tab number required}

WS_ID="${HERDR_WORKSPACE_ID:-}"
PANE_ID="${HERDR_PANE_ID:-}"

if [ -z "$WS_ID" ] || [ -z "$PANE_ID" ]; then
    # Not running inside a managed herdr pane — nothing to do
    exit 0
fi

# Find the tab with number N in the current workspace
TAB_ID=$(herdr tab list --workspace "$WS_ID" \
    | jq -r --argjson n "$N" \
        '.result.tabs[] | select(.number == $n) | .tab_id' \
    2>/dev/null || true)

if [ -n "$TAB_ID" ]; then
    herdr pane move "$PANE_ID" --tab "$TAB_ID" --focus
else
    # Tab N doesn't exist yet — create it and move the pane there
    NEW_TAB=$(herdr tab create --workspace "$WS_ID" \
        | jq -r '.result.tab.tab_id')
    herdr pane move "$PANE_ID" --tab "$NEW_TAB" --focus
fi
