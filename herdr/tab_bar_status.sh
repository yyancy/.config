#!/usr/bin/env bash
# Tab-bar right status: "workspace_label · pane dir".
# Runs on the herdr server with HERDR_ACTIVE_* env vars injected.
set -euo pipefail

WS_ID="${HERDR_ACTIVE_WORKSPACE_ID:-}"
PANE_CWD="${HERDR_ACTIVE_PANE_CWD:-}"

WS_LABEL=""
if [ -n "$WS_ID" ]; then
 WS_LABEL=$(herdr workspace get "$WS_ID" 2>/dev/null | jq -r '.result.workspace.label // empty')
fi

DIR_NAME=""
if [ -n "$PANE_CWD" ]; then
 DIR_NAME=$(basename "$PANE_CWD")
fi

if [ -n "$WS_LABEL" ] && [ -n "$DIR_NAME" ] && [ "$WS_LABEL" != "$DIR_NAME" ]; then
 printf '%s · %s' "$WS_LABEL" "$DIR_NAME"
elif [ -n "$WS_LABEL" ]; then
 printf '%s' "$WS_LABEL"
elif [ -n "$DIR_NAME" ]; then
 printf '%s' "$DIR_NAME"
fi
