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

# The label prefix is the stable logical number managed by these keybindings.
# Herdr's own .number is permanent and cannot be reused after a tab closes.
TAB_LIST=$(herdr tab list --workspace "$WS_ID")
TAB_ID=$(jq -r --argjson n "$N" \
    '.result.tabs[] | select((((.label | split(" ")[0] | tonumber?) // .number) == $n)) | .tab_id' \
    <<<"$TAB_LIST" | head -1)

if [ -n "$TAB_ID" ]; then
    herdr tab focus "$TAB_ID"
else
    # Insert before the first higher number, leaving all existing tabs unchanged.
    INSERT_INDEX=$(jq -r --argjson n "$N" \
        '[.result.tabs[] | select((((.label | split(" ")[0] | tonumber?) // .number) < $n))] | length' \
        <<<"$TAB_LIST")
    NEW_TAB=$(herdr tab create --workspace "$WS_ID" --label "$N" --focus \
        | jq -r '.result.tab.tab_id')
    MOVE_REQUEST=$(jq -nc --arg tab "$NEW_TAB" --argjson index "$INSERT_INDEX" \
        '{id: "move", method: "tab.move", params: {tab_id: $tab, insert_index: $index}}')
    printf '%s\n' "$MOVE_REQUEST" \
        | socat - UNIX-CONNECT:"${HERDR_SOCKET_PATH:-$HOME/.config/herdr/herdr.sock}" \
        | jq -e '.result.type == "tab_list"' >/dev/null
fi
