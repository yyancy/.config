#!/usr/bin/env bash
# vim-tmux-navigator for herdr: forward ctrl+hjkl to vim/fzf, otherwise move pane focus.
# Like tmux, moving back returns to the pane you came from.
# Usage: navigate.sh <left|down|up|right> [h|j|k|l]   (without a key, always move focus)

set -euo pipefail

direction=${1:?direction required}
key=${2:-}
herdr=${HERDR_BIN_PATH:-herdr}
pane=${HERDR_ACTIVE_PANE_ID:?}
socket=${HERDR_SOCKET_PATH:-default}

# Process pattern matches vim_pattern in vim-tmux-navigator
if [ -n "$key" ] && "$herdr" pane process-info --pane "$pane" |
    jq -e 'any(.result.process_info.foreground_processes[];
               .name | test("^g?\\.?(view|l?n?vim?x?|fzf)(diff)?(-wrapped)?$"))' >/dev/null; then
    exec "$herdr" pane send-keys "$pane" "ctrl+$key"
fi

case $direction in
    left) opposite=right ;;
    right) opposite=left ;;
    up) opposite=down ;;
    down) opposite=up ;;
    *) echo "unknown direction: $direction" >&2; exit 1 ;;
esac

# <pane>.<direction> holds the pane to go back to; pane ids are only unique per server
state=${XDG_RUNTIME_DIR:-$HOME/.cache}/herdr-navigate/${socket//\//_}
mkdir -p "$state"

# Is pane $1 still right next to the current pane in $direction?
is_neighbor() {
    "$herdr" pane layout --pane "$pane" |
        jq -e --arg from "$pane" --arg to "$1" --arg dir "$direction" '
            (.result.layout.panes | map({(.pane_id): .rect}) | add) as $rects
            | $rects[$from] as $a | $rects[$to] as $b
            | $b != null and (.result.layout.zoomed | not) and
              if $dir == "left" or $dir == "right" then
                  (if $dir == "left" then $b.x + $b.width == $a.x else $a.x + $a.width == $b.x end)
                  and $b.y < $a.y + $a.height and $a.y < $b.y + $b.height
              else
                  (if $dir == "up" then $b.y + $b.height == $a.y else $a.y + $a.height == $b.y end)
                  and $b.x < $a.x + $a.width and $a.x < $b.x + $b.width
              end' >/dev/null
}

target=$(cat "$state/$pane.$direction" 2>/dev/null || true)
if [ -n "$target" ] && is_neighbor "$target"; then
    # "pane focus" only takes a direction; "zoom --off" is the CLI way to focus a pane by id
    "$herdr" pane zoom "$target" --off >/dev/null
else
    target=$("$herdr" pane focus --direction "$direction" --pane "$pane" |
        jq -r '.result.focus | select(.changed) | .focused_pane_id')
fi

if [ -n "$target" ]; then
    printf '%s\n' "$pane" >"$state/$target.$opposite"
fi
