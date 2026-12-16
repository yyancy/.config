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

# Match Alt+N's stable logical numbers stored in the tab label prefix.
TAB_LIST=$(herdr tab list --workspace "$WS_ID")
TAB_ID=$(jq -r --argjson n "$N" \
    '.result.tabs[] | select((((.label | split(" ")[0] | tonumber?) // .number) == $n)) | .tab_id' \
    <<<"$TAB_LIST" | head -1)

if [ -n "$TAB_ID" ]; then
    herdr pane move "$PANE_ID" --tab "$TAB_ID" --split right --focus
else
    INSERT_INDEX=$(jq -r --argjson n "$N" \
        '[.result.tabs[] | select((((.label | split(" ")[0] | tonumber?) // .number) < $n))] | length' \
        <<<"$TAB_LIST")
    NEW_TAB=$(herdr tab create --workspace "$WS_ID" --label "$N" \
        | jq -r '.result.tab.tab_id')
    MOVE_REQUEST=$(jq -nc --arg tab "$NEW_TAB" --argjson index "$INSERT_INDEX" \
        '{id: "move", method: "tab.move", params: {tab_id: $tab, insert_index: $index}}')
    printf '%s\n' "$MOVE_REQUEST" \
        | socat - UNIX-CONNECT:"${HERDR_SOCKET_PATH:-$HOME/.config/herdr/herdr.sock}" \
        | jq -e '.result.type == "tab_list"' >/dev/null
    herdr pane move "$PANE_ID" --tab "$NEW_TAB" --split right --focus
fi
