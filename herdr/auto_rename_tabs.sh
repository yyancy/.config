#!/usr/bin/env bash
# Auto-rename tabs based on the focused pane's cwd and running process.
# Format: "1 nvim ~/.config" or "2 claude herdr"
set -euo pipefail

INTERVAL=2

get_foreground_process() {
    local pane_id="$1"

    # Try to get process name from herdr pane info
    # First check if there's an agent running
    local agent=$(herdr pane list 2>/dev/null | jq -r ".result.panes[] | select(.pane_id == \"$pane_id\") | .agent // empty" 2>/dev/null | head -1)

    if [ -n "$agent" ]; then
        echo "$agent"
        return
    fi

    # Try to get from terminal title if it contains a command
    local title=$(herdr pane list 2>/dev/null | jq -r ".result.panes[] | select(.pane_id == \"$pane_id\") | .terminal_title_stripped // empty" 2>/dev/null | head -1)

    # Extract program name from common patterns
    if [[ "$title" =~ ^([a-z0-9]+) ]]; then
        echo "${BASH_REMATCH[1]}"
        return
    fi

    # Fallback: empty if no process found
    echo ""
}

get_cwd() {
    local tab_id="$1"

    # Get all panes in this tab, prefer focused pane
    local pane_data=$(herdr pane list 2>/dev/null | jq -r ".result.panes[] | select(.tab_id == \"$tab_id\") | @json" 2>/dev/null | head -1)

    if [ -z "$pane_data" ]; then
        return 1
    fi

    local cwd=$(echo "$pane_data" | jq -r '.cwd // empty')
    echo "$cwd"
}

get_tab_label() {
    local tab_id="$1"
    local tab_number="$2"

    # Get focused pane in this tab
    local pane_id=$(herdr pane list 2>/dev/null | jq -r ".result.panes[] | select(.tab_id == \"$tab_id\" and .focused) | .pane_id" 2>/dev/null | head -1)

    if [ -z "$pane_id" ]; then
        # No focused pane, get first pane
        pane_id=$(herdr pane list 2>/dev/null | jq -r ".result.panes[] | select(.tab_id == \"$tab_id\") | .pane_id" 2>/dev/null | head -1)
    fi

    if [ -z "$pane_id" ]; then
        echo "?"
        return
    fi

    # Get cwd
    local cwd=$(get_cwd "$tab_id")
    local cwd_name=""
    if [ -n "$cwd" ]; then
        cwd_name=$(basename "$cwd")
    fi

    # Get foreground process
    local process=$(get_foreground_process "$pane_id")

    # Build label: "number process dir" or "number dir"
    local label="$tab_number"

    if [ -n "$process" ]; then
        label="$label $process"
    fi

    if [ -n "$cwd_name" ]; then
        label="$label $cwd_name"
    fi

    echo "$label"
}

main() {
    while true; do
        # Get all tabs
        local tabs=$(herdr tab list 2>/dev/null | jq -r '.result.tabs[] | @json' 2>/dev/null || echo "")

        while IFS= read -r tab_json; do
            [ -z "$tab_json" ] && continue

            local tab_id=$(echo "$tab_json" | jq -r '.tab_id')
            local tab_number=$(echo "$tab_json" | jq -r '.number')
            local current_label=$(echo "$tab_json" | jq -r '.label')

            # Get the desired label
            local desired_label=$(get_tab_label "$tab_id" "$tab_number")

            # Only rename if changed
            if [ "$desired_label" != "$current_label" ] && [ "$desired_label" != "?" ]; then
                herdr tab rename "$tab_id" "$desired_label" 2>/dev/null || true
            fi
        done <<< "$(echo "$tabs")"

        sleep "$INTERVAL"
    done
}

main "$@"
