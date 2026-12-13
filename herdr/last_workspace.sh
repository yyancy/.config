#!/usr/bin/env bash
# Toggle between the two most recently focused workspaces.
# State stored in ~/.cache/herdr/last_workspace (current, previous).

set -euo pipefail

CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/herdr"
STATE_FILE="$CACHE_DIR/last_workspace"
mkdir -p "$CACHE_DIR"

CURRENT=$(herdr workspace list \
    | jq -r '.result.workspaces[] | select(.focused==true) | .workspace_id' \
    | head -1)
[ -z "$CURRENT" ] && exit 0

# Read saved state: line1=current, line2=previous
SAVED_CURRENT=""
SAVED_PREV=""
if [ -f "$STATE_FILE" ]; then
    SAVED_CURRENT=$(sed -n '1p' "$STATE_FILE")
    SAVED_PREV=$(sed -n '2p' "$STATE_FILE")
fi

if [ "$CURRENT" = "$SAVED_CURRENT" ] && [ -n "$SAVED_PREV" ]; then
    # Still on the same workspace — jump to previous
    herdr workspace focus "$SAVED_PREV"
    # Swap the two entries
    printf '%s\n%s\n' "$SAVED_PREV" "$CURRENT" > "$STATE_FILE"
else
    # Workspace changed externally (user navigated another way) — record it
    printf '%s\n%s\n' "$CURRENT" "${SAVED_CURRENT:-$CURRENT}" > "$STATE_FILE"
    # Then jump to whatever was previous
    if [ -n "$SAVED_CURRENT" ] && [ "$SAVED_CURRENT" != "$CURRENT" ]; then
        herdr workspace focus "$SAVED_CURRENT"
        printf '%s\n%s\n' "$SAVED_CURRENT" "$CURRENT" > "$STATE_FILE"
    fi
fi
