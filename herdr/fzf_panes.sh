#!/usr/bin/env bash
# Herdr fzf pane selector — analogous to tmux/fzf_panes.tmux
# Bound to prefix+ctrl+p in herdr/config.toml

command -v fzf &>/dev/null || { echo "fzf not found"; sleep 2; exit 1; }
command -v jq  &>/dev/null || { echo "jq not found";  sleep 2; exit 1; }

# Collect all workspace IDs and labels
WS_JSON=$(herdr workspace list)

# Build raw data lines: tab_id <TAB> pane_id <TAB> ws_label <TAB> title <TAB> cwd
LINES=$(echo "$WS_JSON" \
    | jq -r '.result.workspaces[] | .workspace_id + "\t" + (.label // .workspace_id)' \
    | while IFS=$'\t' read -r ws_id ws_label; do
        herdr pane list --workspace "$ws_id" \
            | jq -r --arg wl "$ws_label" \
                '.result.panes[] |
                 [.tab_id, .pane_id, $wl,
                  (.terminal_title_stripped // ""),
                  .foreground_cwd] | join("\t")'
    done)

[ -z "$LINES" ] && exit 0

CURRENT_TAB="${HERDR_TAB_ID:-}"
HOME_ESC=$(printf '%s' "$HOME" | sed 's|[[\.*^$()+?{|]|\\&|g')

# Format for fzf: mark current tab with *, abbreviate $HOME as ~
DISPLAY=$(echo "$LINES" | awk -F'\t' \
    -v cur="$CURRENT_TAB" \
    -v home="$HOME" \
    'BEGIN { printf " %-13s  %-9s  %-8s  %-22s  %s\n",
             "TAB","PANE","WS","TITLE","CWD" }
     {
       mark = ($1 == cur) ? "*" : " "
       cwd  = $5
       sub("^" home, "~", cwd)
       printf "%s %-13s  %-9s  %-8s  %-22s  %s\n",
              mark, $1, $2, $3, $4, cwd
     }')

SELECTED=$(echo "$DISPLAY" \
    | fzf --header-lines=1 \
          --reverse \
          --info=inline \
          --prompt="pane> " \
          --ansi)

[ -z "$SELECTED" ] && exit 0

# Extract tab_id from column 2 of the selected line (after the mark char + space)
TAB_ID=$(echo "$SELECTED" | awk '{print $2}')
[ -n "$TAB_ID" ] && herdr tab focus "$TAB_ID"
