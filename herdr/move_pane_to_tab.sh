#!/usr/bin/env bash
# Move current pane to tab number N — analogous to tmux-tilish alt+shift+N
# Usage: move_pane_to_tab.sh <N>

set -euo pipefail

N=${1:?tab number required}

if [ -n "${HERDR_WORKSPACE_ID:-}" ]; then
    WS_ID="$HERDR_WORKSPACE_ID"
else
    WS_ID=$(herdr workspace list \
        | jq -r '.result.workspaces[] | select(.focused==true) | .workspace_id' \
        | head -1)
fi

if [ -n "${HERDR_PANE_ID:-}" ]; then
    PANE_ID="$HERDR_PANE_ID"
else
    PANE_ID=$(herdr pane list --workspace "$WS_ID" \
        | jq -r '.result.panes[] | select(.focused==true) | .pane_id' \
        | head -1)
fi

[ -z "$WS_ID" ] || [ -z "$PANE_ID" ] && exit 0

TAB_ID=$(herdr tab list --workspace "$WS_ID" \
    | jq -r --argjson n "$N" \
        '.result.tabs[] | select(.number == $n) | .tab_id' \
    2>/dev/null || true)

if [ -n "$TAB_ID" ]; then
    herdr pane move "$PANE_ID" --tab "$TAB_ID" --focus
else
    NEW_TAB=$(herdr tab create --workspace "$WS_ID" \
        | jq -r '.result.tab.tab_id')
    herdr pane move "$PANE_ID" --tab "$NEW_TAB" --focus
fi
