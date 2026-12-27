#!/usr/bin/env bash
# Event-driven tab renaming - responds to actual changes only
# Also records the tab focus history used by last_tab.sh
# More efficient than polling (like tmux does)
#
# Debugging: set HERDR_RENAME_LOG to a file path to trace events and renames.
set -uo pipefail

SOCKET_PATH="${HERDR_SOCKET_PATH:-$HOME/.config/herdr/herdr.sock}"
LOG_PATH="${HERDR_RENAME_LOG:-}"
HISTORY_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/herdr/last_tab/${SOCKET_PATH//\//_}"

# Must match the socket API schema (`herdr api schema --json`): the server
# rejects the whole request and drops the connection if any entry is invalid,
# e.g. a subscription that needs extra fields such as pane.agent_status_changed.
SUBSCRIBE_REQUEST='{"id":"sub","method":"events.subscribe","params":{"subscriptions":[{"type":"tab.focused"},{"type":"tab.created"},{"type":"tab.closed"},{"type":"tab.moved"},{"type":"pane.focused"},{"type":"pane.updated"},{"type":"pane.created"}]}}'

log() {
    [ -z "$LOG_PATH" ] || printf '%s %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*" >>"$LOG_PATH"
}

# record_focus <workspace_id> <tab_id>: line1 = current tab, line2 = previous tab
record_focus() {
    local file="$HISTORY_DIR/$1" current="" previous=""
    [ -f "$file" ] && { read -r current; read -r previous; } <"$file"
    [ "$2" = "$current" ] && return 0
    mkdir -p "$HISTORY_DIR" && printf '%s\n%s\n' "$2" "$current" >"$file"
}

# Remember each workspace's active tab, so the first switch can already be undone
seed_history() {
    herdr workspace list 2>/dev/null | jq -r '.result.workspaces[] | "\(.workspace_id) \(.active_tab_id)"' 2>/dev/null |
        while read -r ws tab_id; do
            record_focus "$ws" "$tab_id"
        done
}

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
    [ "$label" = "$current_label" ] && return 0

    herdr tab rename "$tab_id" "$label" 2>/dev/null || return 0
    log "renamed tab $tab_id -> $label"
}

# Prints the tab id an event refers to, or fails if the event is irrelevant.
# Events are envelopes: {"event":"tab_focused","data":{"tab_id":...}}.
# The tab id location differs per event: tab_focused carries it directly,
# tab_created / pane_* nest it inside a tab or pane object.
event_tab_id() {
    local event_type tab_id
    event_type=$(jq -r '.event // empty' <<<"$1" 2>/dev/null)

    case "$event_type" in
        tab_focused)
            tab_id=$(jq -r '.data.tab_id // empty' <<<"$1" 2>/dev/null)
            ;;
        tab_created)
            tab_id=$(jq -r '.data.tab.tab_id // empty' <<<"$1" 2>/dev/null)
            ;;
        pane_updated|pane_created)
            tab_id=$(jq -r '.data.pane.tab_id // empty' <<<"$1" 2>/dev/null)
            ;;
        pane_focused)
            local pane_id=$(jq -r '.data.pane_id // empty' <<<"$1" 2>/dev/null)
            tab_id=$(herdr pane list 2>/dev/null | jq -r --arg pane "$pane_id" '.result.panes[] | select(.pane_id == $pane) | .tab_id' 2>/dev/null | head -1)
            ;;
        *)
            return 1
            ;;
    esac

    [ -n "$tab_id" ] || return 1
    echo "$tab_id"
}

rename_all() {
    # Preserve the logical number in the label; other tabs must not renumber it.
    herdr tab list 2>/dev/null | jq -r '.result.tabs[] | "\(.tab_id) \(((.label | split(" ")[0] | tonumber?) // .number))"' 2>/dev/null | \
        while read -r tab_id tab_number; do
            rename_tab "$tab_id" "$tab_number"
        done
}

# Returns when the event stream ends (server closed the connection or is down).
# The read loop runs in the main shell (not a pipeline subshell) so that no
# part of this daemon outlives it if it is killed.
listen() {
    local line event_type tab_id tab_number
    # nc keeps reading after the request line reaches EOF, and exits by itself
    # once the server closes the socket.
    while IFS= read -r line; do
        case "$line" in
            *'"error"'*) log "subscribe rejected: $line" ;;
        esac

        event_type=$(jq -r '.event // empty' <<<"$line" 2>/dev/null)
        if [ "$event_type" = "tab_closed" ] || [ "$event_type" = "tab_moved" ]; then
            # Refresh metadata while preserving every tab's logical number.
            rename_all
            log "event $event_type -> renamed all tabs"
            continue
        fi

        if [ "$event_type" = "tab_focused" ]; then
            record_focus "$(jq -r '.data.workspace_id' <<<"$line")" "$(jq -r '.data.tab_id' <<<"$line")"
        fi

        tab_id=$(event_tab_id "$line") || continue
        tab_number=$(herdr tab list 2>/dev/null | jq -r --arg tab "$tab_id" '.result.tabs[] | select(.tab_id == $tab) | (((.label | split(" ")[0] | tonumber?) // .number))' 2>/dev/null | head -1)
        [ -n "$tab_number" ] || continue

        rename_tab "$tab_id" "$tab_number"
        log "event $event_type -> tab $tab_id"
    done < <(printf '%s\n' "$SUBSCRIBE_REQUEST" | exec nc -U "$SOCKET_PATH" 2>/dev/null)

    log "event stream closed"
}

main() {
    # Initial rename all tabs
    rename_all

    # Listen to socket events (like tmux, respond only to changes).
    # Reconnect when the stream drops, e.g. after a herdr server restart.
    while true; do
        seed_history
        listen
        sleep 2
    done
}

main "$@"
