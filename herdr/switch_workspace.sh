#!/usr/bin/env bash
# Switch to workspace number N; create it if it doesn't exist.
# Usage: switch_workspace.sh <N>
# Also updates ~/.cache/herdr/last_workspace for last_workspace.sh toggling.

set -euo pipefail

N=${1:?workspace number required}

CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/herdr"
STATE_FILE="$CACHE_DIR/last_workspace"
mkdir -p "$CACHE_DIR"

WS_LIST=$(herdr workspace list)

CURRENT=$(echo "$WS_LIST" \
    | jq -r '.result.workspaces[] | select(.focused==true) | .workspace_id' \
    | head -1)

TARGET=$(echo "$WS_LIST" \
    | jq -r --argjson n "$N" \
        '.result.workspaces[] | select(.number == $n) | .workspace_id' \
    | head -1)

# Save current as "previous" before switching
[ -n "$CURRENT" ] && printf '%s\n%s\n' "${TARGET:-$CURRENT}" "$CURRENT" > "$STATE_FILE"

if [ -n "$TARGET" ]; then
    herdr workspace focus "$TARGET"
else
    herdr workspace create --focus
fi
