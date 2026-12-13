#!/usr/bin/env bash
# Event-driven tab renaming - responds to actual changes only
# More efficient than polling (like tmux does)
set -euo pipefail

SOCKET_PATH="${HERDR_SOCKET_PATH:-$HOME/.config/herdr/herdr.sock}"

get_foreground_process() {
    local pane_id="$1"
    local agent=$(herdr pane list 2>/dev/null | jq -r ".result.panes[] | select(.pane_id == \"$pane_id\") | .agent // empty" 2>/dev/null | head -1)
    if [ -n "$agent" ]; then
        echo "$agent"
        return
    fi

    local title=$(herdr pane list 2>/dev/null | jq -r ".result.panes[] | select(.pane_id == \"$pane_id\") | .terminal_title_stripped // empty" 2>/dev/null | head -1)
    if [[ "$title" =~ ^([a-z0-9]+) ]]; then
        echo "${BASH_REMATCH[1]}"
    fi
}

get_cwd() {
    local tab_id="$1"
    local pane_data=$(herdr pane list 2>/dev/null | jq -r ".result.panes[] | select(.tab_id == \"$tab_id\") | @json" 2>/dev/null | head -1)
    [ -n "$pane_data" ] && echo "$pane_data" | jq -r '.cwd // empty'
}

rename_tab() {
    local tab_id="$1"
    local tab_number="$2"

    local pane_id=$(herdr pane list 2>/dev/null | jq -r ".result.panes[] | select(.tab_id == \"$tab_id\" and .focused) | .pane_id" 2>/dev/null | head -1)
    [ -z "$pane_id" ] && pane_id=$(herdr pane list 2>/dev/null | jq -r ".result.panes[] | select(.tab_id == \"$tab_id\") | .pane_id" 2>/dev/null | head -1)
    [ -z "$pane_id" ] && return

    local cwd=$(get_cwd "$tab_id")
    local cwd_name=$([ -n "$cwd" ] && basename "$cwd" || echo "")
    local process=$(get_foreground_process "$pane_id")

    local label="$tab_number"
    [ -n "$process" ] && label="$label $process"
    [ -n "$cwd_name" ] && label="$label $cwd_name"

    local current_label=$(herdr tab list 2>/dev/null | jq -r ".result.tabs[] | select(.tab_id == \"$tab_id\") | .label" 2>/dev/null)
    [ "$label" != "$current_label" ] && herdr tab rename "$tab_id" "$label" 2>/dev/null || true
}

main() {
    # Initial rename all tabs
    herdr tab list 2>/dev/null | jq -r '.result.tabs[] | "\(.tab_id) \(.number)"' 2>/dev/null | \
        while read tab_id tab_number; do
            rename_tab "$tab_id" "$tab_number"
        done

    # Listen to socket events (like tmux, respond only to changes)
    {
        echo '{"id":"sub","method":"events.subscribe","params":{"subscriptions":[{"type":"tab.focused"},{"type":"tab.created"},{"type":"pane.focused"},{"type":"pane.updated"},{"type":"pane.agent_status_changed"}]}}'
        while true; do sleep 3600; done
    } | socat - UNIX-CONNECT:"$SOCKET_PATH" 2>/dev/null | while IFS= read -r line; do
        [ -z "$line" ] && continue

        local event_type=$(echo "$line" | jq -r '.type // empty' 2>/dev/null)
        [ -z "$event_type" ] && continue

        case "$event_type" in
            tab.focused|tab.created|pane.focused|pane.updated|pane.agent_status_changed)
                local tab_id=$(echo "$line" | jq -r '.tab_id // .params.tab_id // empty' 2>/dev/null)
                if [ -n "$tab_id" ]; then
                    local tab_number=$(herdr tab list 2>/dev/null | jq -r ".result.tabs[] | select(.tab_id == \"$tab_id\") | .number" 2>/dev/null)
                    [ -n "$tab_number" ] && rename_tab "$tab_id" "$tab_number"
                fi
                ;;
        esac
    done
}

main "$@"
