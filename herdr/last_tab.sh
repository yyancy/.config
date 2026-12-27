#!/usr/bin/env bash
# Toggle between the two most recently focused tabs of a workspace (tmux last-window).
# History is recorded by auto_rename_tabs_event_driven.sh:
# one file per workspace, line1 = current tab, line2 = previous tab.

set -euo pipefail

ws=${HERDR_ACTIVE_WORKSPACE_ID:?}
socket=${HERDR_SOCKET_PATH:-$HOME/.config/herdr/herdr.sock}
herdr=${HERDR_BIN_PATH:-herdr}
file=${XDG_CACHE_HOME:-$HOME/.cache}/herdr/last_tab/${socket//\//_}/$ws

[ -f "$file" ] || exit 0
{ read -r current && read -r previous; } <"$file" || exit 0

"$herdr" tab focus "$previous" >/dev/null 2>&1 || exit 0
# record right away so that a quick second press toggles back
printf '%s\n%s\n' "$previous" "$current" >"$file"
