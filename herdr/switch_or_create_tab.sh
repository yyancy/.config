#!/usr/bin/env bash
# Switch to tab number N in the current workspace; create it if it doesn't exist.
# Analogous to tmux-tilish alt+N (bind_switch).
# Usage: switch_or_create_tab.sh <N>

set -euo pipefail

N=${1:?tab number required}

WS_ID="${HERDR_WORKSPACE_ID:-}"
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
