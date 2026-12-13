#!/usr/bin/env bash
# Switch to tab number N in the current workspace; create it if it doesn't exist.
# Analogous to tmux-tilish alt+N (bind_switch).
# Usage: switch_or_create_tab.sh <N>

set -euo pipefail

N=${1:?tab number required}

# Use injected env var if present, otherwise query focused workspace
if [ -n "${HERDR_WORKSPACE_ID:-}" ]; then
    WS_ID="$HERDR_WORKSPACE_ID"
else
    WS_ID=$(herdr workspace list \
        | jq -r '.result.workspaces[] | select(.focused==true) | .workspace_id' \
        | head -1)
fi

[ -z "$WS_ID" ] && exit 0

TAB_ID=$(herdr tab list --workspace "$WS_ID" \
    | jq -r --argjson n "$N" \
        '.result.tabs[] | select(.number == $n) | .tab_id' \
    2>/dev/null || true)

if [ -n "$TAB_ID" ]; then
    herdr tab focus "$TAB_ID"
else
    herdr tab create --workspace "$WS_ID" --focus
fi
