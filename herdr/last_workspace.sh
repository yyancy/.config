#!/usr/bin/env bash
# Toggle between the two most recently focused workspaces.
# State stored in ~/.cache/herdr/last_workspace (line1=current, line2=previous).
# Updated by switch_workspace.sh on every workspace switch.

set -euo pipefail

CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/herdr"
STATE_FILE="$CACHE_DIR/last_workspace"
mkdir -p "$CACHE_DIR"

CURRENT=$(herdr workspace list \
    | jq -r '.result.workspaces[] | select(.focused==true) | .workspace_id' \
    | head -1)
[ -z "$CURRENT" ] && exit 0

SAVED_PREV=""
if [ -f "$STATE_FILE" ]; then
    SAVED_PREV=$(sed -n '2p' "$STATE_FILE")
fi

# Fall back to cycling if no history
if [ -z "$SAVED_PREV" ] || [ "$SAVED_PREV" = "$CURRENT" ]; then
    herdr workspace list \
        | jq -r '.result.workspaces[] | .workspace_id' \
        | grep -v "$CURRENT" | head -1 \
        | xargs -r herdr workspace focus
    exit 0
fi

herdr workspace focus "$SAVED_PREV"
printf '%s\n%s\n' "$SAVED_PREV" "$CURRENT" > "$STATE_FILE"
