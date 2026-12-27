# Herdr Configuration

Event-driven terminal workspace manager with auto-renaming tabs. Displays tab format: `1 .config`, `2 claude herdr`, `3 vi .config`

## Overview

This directory contains a complete herdr configuration with:
- **Event-driven tab auto-renaming** — tabs show directory and running process
- **Workspace and tab management** — keyboard shortcuts for efficient workflow
- **Universal shell support** — works with Fish and Zsh (auto-detects at startup)
- **Pane navigation** — vim-style and direct keybindings
- **Custom scripts** — workspace switching, pane management, fzf integration

## Quick Start

### Installation

**Option 1: Full config clone (recommended)**
```bash
cd ~
git clone git@github.com:yyancy/.config.git ~/.config
herdr --version  # Verify herdr is installed
zsh  # or fish - auto-enables tab renaming
```

**Option 2: Automated setup**
```bash
bash ~/.config/herdr/setup_herdr_tab_renaming.sh
# Interactive: detects shell, sets up config, optional systemd
```

**Option 3: Manual setup**
```bash
mkdir -p ~/.config/herdr ~/.config/shell/core
cp herdr/auto_rename_tabs_event_driven.sh ~/.config/herdr/
cp shell/core/herdr_auto_rename.sh ~/.config/shell/core/

# Add to ~/.zshrc:
if [ -f "$HOME/.config/shell/core/herdr_auto_rename.sh" ]; then
  . "$HOME/.config/shell/core/herdr_auto_rename.sh"
fi
```

### Dependencies

```bash
# macOS
brew install herdr socat jq

# Ubuntu/Debian
sudo apt install herdr socat jq
```

## Keyboard Shortcuts

**Prefix key**: `Ctrl+a`

### Workspace Navigation

| Key | Action | Notes |
|-----|--------|-------|
| `prefix+s` | Workspace picker | Browse all workspaces |
| `prefix+[` | Previous workspace | Move left |
| `prefix+]` | Next workspace | Move right |
| `prefix+backtick` | Toggle last workspace | Like tmux `prefix+l` |
| `prefix+ctrl+1..9` | Go to workspace N | Direct jump |
| `alt+1..9` | Switch/create tab N | Tilish-style |

### Tab Navigation

| Key | Action | Notes |
|-----|--------|-------|
| `prefix+ctrl+h` | Previous tab | Move left |
| `prefix+ctrl+l` | Next tab | Move right |
| `prefix+ctrl+c` | New workspace | Creates new workspace with tab |
| `alt+1..9` | Switch to tab N | Create if doesn't exist |
| `alt+shift+1..9` | Move pane to tab N | Move current pane to target tab |

### Pane Navigation

| Key | Action | Notes |
|-----|--------|-------|
| `prefix+h` | Focus left pane | Vim-style |
| `prefix+j` | Focus down pane | Vim-style |
| `prefix+k` | Focus up pane | Vim-style |
| `prefix+l` | Focus right pane | Frees up `prefix+l` for last_pane |
| `prefix+right` | Focus right pane | Arrow key alternative |
| `alt+h/j/k/l` | Focus pane | Direct vim-tmux-navigator style |
| `ctrl+h/j/k/l` | Focus pane | Passed through to vim/fzf (`navigate.sh`); nvim hands over at its edge |
| `prefix+l` | Last focused pane | Toggle between two panes |

### Pane Operations

| Key | Action | Notes |
|-----|--------|-------|
| `prefix+minus` | Split horizontal | Top/bottom, retains cwd |
| `prefix+\|` | Split vertical | Left/right, retains cwd |
| `prefix+shift+h` | Resize left | Direct resize, no mode entry |
| `prefix+shift+j` | Resize down | Direct resize, no mode entry |
| `prefix+shift+k` | Resize up | Direct resize, no mode entry |
| `prefix+shift+l` | Resize right | Direct resize, no mode entry |
| `alt+z` / `prefix+z` | Zoom pane | Toggle maximize |
| `prefix+x` | Close pane | Confirm not needed |
| `prefix+e` | Edit scrollback | Open in $EDITOR |

### Configuration & Misc

| Key | Action | Notes |
|-----|--------|-------|
| `prefix+r` | Reload config | Apply changes without restart |
| `prefix+shift+r` | Resize mode | Enter vi-style resize mode |
| `prefix+g` | Lazygit popup | 80% × 80% floating window |
| `prefix+ctrl+p` | Fuzzy pane picker | fzf-based pane selector |
| `prefix+ctrl+f` | Goto | Smart navigation menu |
| `prefix+?` | Keybinding help | View all shortcuts |

## Features

### Tab Auto-Renaming

Tabs automatically display: `number process directory` (numbers stay fixed when other tabs close or move)

**Examples:**
- `1 .config` — inactive tab in .config directory
- `2 claude herdr` — claude agent running in herdr directory
- `3 nvim fish` — nvim editor in fish directory

**How it works:**
- Event-driven (not polling)
- Subscribes to: `tab.focused`, `tab.created`, `tab.closed`, `tab.moved`, `pane.focused`, `pane.updated`, `pane.created`
- Updates only on actual state changes
- Reconnects automatically if the herdr server restarts
- Zero CPU overhead

See [`TAB_RENAMING.md`](./TAB_RENAMING.md) for complete documentation.

### Workspace Management

**Key concepts:**
- **Workspace** — independent layout with multiple tabs
- **Tab** — container with multiple panes
- **Pane** — individual shell session

**Quick workflows:**

```bash
# Create new workspace
prefix+ctrl+c

# Switch workspace
prefix+[ / prefix+]  # or prefix+ctrl+1..9

# Pick workspace
prefix+s

# Quick tab switching
alt+1..9  # Create if needed
```

### Pane Utilities

**Navigation scripts:**
- `fzf_panes.sh` — Interactive pane selection with fzf (`prefix+ctrl+p`)
- `switch_or_create_tab.sh` — Alt+1..9 bindings
- `move_pane_to_tab.sh` — Move pane to other tab
- `last_tab.sh` — Toggle between the last two tabs (``alt+` ``); history comes from the tab renaming daemon
- `navigate.sh` — `alt/ctrl+h/j/k/l` pane focus: returns to the pane you came from; `ctrl` passes through to vim/fzf
- `switch_workspace.sh` — Workspace quick-switch
- `last_workspace.sh` — Toggle between workspaces
- `tab_bar_status.sh` — Display focused pane info in tab bar

## Configuration

### Main Config File

**`config.toml`** — All settings in one place:

```toml
[theme]
name = "dracula"

[ui]
prompt_new_tab_name = false      # Don't ask for name each time
host_cursor = "native"            # Use native cursor format
tab_bar_position = "top"          # or "bottom"

# Right-side tab bar status display
[[ui.tab_bar_right]]
type = "command"
command = "bash ~/.config/herdr/tab_bar_status.sh"
timeout_seconds = 5

[keys]
prefix = "ctrl+a"                 # Main prefix key

# Named keybindings (complete list in config.toml)
previous_tab = "prefix+ctrl+h"
next_tab = "prefix+ctrl+l"
# ... etc
```

**Custom commands** — Defined as `[[keys.command]]` entries:

```toml
[[keys.command]]
key = "alt+1"
type = "shell"
command = "bash ~/.config/herdr/switch_or_create_tab.sh 1"

[[keys.command]]
key = "prefix+g"
type = "popup"
command = "lazygit"
width = "80%"
height = "80%"
```

### Shell Integration

**Fish** — Auto-sourced from `fish/conf.d/30-tool.fish`:
```fish
if type -q herdr
    pgrep -f 'bash.*auto_rename_tabs.*event' >/dev/null 2>&1
    or bash ~/.config/herdr/auto_rename_tabs_event_driven.sh >/dev/null 2>&1 &
end
```

**Zsh** — Auto-sourced from `zsh/.zshrc`:
```bash
if [ -f "$HOME/.config/shell/core/herdr_auto_rename.sh" ]; then
  . "$HOME/.config/shell/core/herdr_auto_rename.sh"
fi
```

Both integrate the daemon startup directly in the shell init. Fish uses native fish syntax; zsh/bash source the central `shell/core/herdr_auto_rename.sh` module.

## File Structure

```
herdr/
├── README.md                           # This file
├── TAB_RENAMING.md                     # Tab renaming documentation
├── config.toml                         # Main herdr configuration
├── auto_rename_tabs_event_driven.sh    # Event-driven daemon
├── setup_herdr_tab_renaming.sh         # Universal installer
│
├── fzf_panes.sh                        # Interactive pane picker
├── switch_or_create_tab.sh             # Alt+1..9 handlers
├── switch_workspace.sh                 # Workspace quick-switch
├── last_workspace.sh                   # Workspace toggle
├── move_pane_to_tab.sh                 # Move pane to tab
├── navigate.sh                         # ctrl+hjkl vim-aware pane focus
├── tab_bar_status.sh                   # Tab bar display formatter
│
└── [runtime files - not tracked]
    ├── herdr.sock                      # Socket IPC
    ├── herdr-server.log                # Server logs
    ├── herdr-client.log                # Client logs
    └── session.json                    # Session state

shell/core/
├── herdr_auto_rename.sh                # POSIX startup module
└── [other config]

fish/conf.d/
├── 30-tool.fish                        # Tool initialization (includes herdr)
└── [other tool configs]

zsh/
├── .zshrc                              # Main zsh config (includes herdr)
└── [other zsh configs]
```

## Common Tasks

### Create New Workspace

```
prefix+ctrl+c
# Creates new workspace with fresh tab
```

### Switch Between Workspaces

```
# Method 1: Picker
prefix+s
(fzf interface appears)

# Method 2: Direct jump
prefix+ctrl+1  # workspace 1
prefix+ctrl+2  # workspace 2

# Method 3: Adjacent
prefix+[  # previous
prefix+]  # next

# Method 4: Toggle last
prefix+backtick
```

### Split Panes

```
# Horizontal split (top/bottom)
prefix+-

# Vertical split (left/right)
prefix+|

# Both retain current working directory
```

### Resize Pane

```
# Direct resize (no mode entry needed)
prefix+shift+h  # resize left
prefix+shift+j  # resize down
prefix+shift+k  # resize up
prefix+shift+l  # resize right

# Or enter resize mode
prefix+shift+r
# Then use hjkl to resize
```

### Move Pane to Different Tab

```
# From pane in tab 1, move to tab 2
alt+shift+2

# Works even if tab doesn't exist yet
```

### Interactive Pane Selection

```
prefix+ctrl+p
# Opens fzf to pick among all panes
# Shows pane content preview
```

### View Tab Information

```
herdr tab list | jq '.result.tabs[] | {number, label}'
```

### View All Panes

```
herdr pane list | jq '.result.panes[] | {pane_id, cwd, terminal_title}'
```

### Export Current Layout

```
herdr layout export
# Outputs portable layout as JSON
```

## Advanced Usage

### Programmatic Control

Use herdr's socket API for scripting:

```bash
# Focus a pane
herdr pane focus w1:p1

# Rename a tab
herdr tab rename w1:t1 "my-tab"

# Wait for agent completion
herdr agent wait w1:p1 --until done

# Subscribe to events
herdr events subscribe --workspace w1
```

See [`herdr api schema`](https://herdr.dev/socket-api.mdx) for full API.

### Custom Hooks

Add shell functions in `~/.config/herdr/hooks/` to run on events.

### Theme Customization

Built-in themes: `dracula`, `catppuccin`, `gruvbox`, `tokyo-night`, etc.

```toml
[theme]
name = "tokyo-night"
auto_switch = true
light_name = "tokyo-night-day"
```

Override colors:

```toml
[theme.custom]
accent = "#a6e3a1"
blue = "#89b4fa"
red = "#f38ba8"
```

## Troubleshooting

### Tab renaming not working

```bash
# Check if daemon is running
pgrep -f 'auto_rename_tabs.*event'

# If not, start manually
bash ~/.config/herdr/auto_rename_tabs_event_driven.sh &

# Check herdr socket exists
ls -l ~/.config/herdr/herdr.sock

# Trace what the daemon receives (events and renames)
pkill -f 'auto_rename_tabs.*event'
HERDR_RENAME_LOG=/tmp/herdr-rename.log bash ~/.config/herdr/auto_rename_tabs_event_driven.sh &
tail -f /tmp/herdr-rename.log

# View herdr server logs
tail -f ~/.config/herdr/herdr-server.log
```

### Keybindings not working

```bash
# Verify config is valid
herdr config check

# Reload config
herdr server reload-config
# or
prefix+r

# Check specific binding
herdr --help | grep "prefix"
```

### Pane stuck in zombie state

```bash
# Close pane cleanly
prefix+x

# Or kill from CLI
herdr pane close w1:p1
```

### Font/rendering issues

```bash
# Reset terminal after theme change
kill -WINCH $$

# Or restart herdr client
herdr terminal attach
```

## Tips & Tricks

### Faster Navigation

- Learn `prefix+ctrl+h/l` for tab switching (muscle memory from vim)
- Use `alt+h/j/k/l` for pane focus (direct, no prefix needed)
- Bind frequently-used workspaces to `prefix+ctrl+N`

### Smart Workflows

```bash
# Create dev workspace with multiple panes
prefix+ctrl+c              # new workspace
prefix+|                   # split vertical
alt+j                      # focus bottom pane
# Now you have editor (top) + terminal (bottom)

# Quick task switching
prefix+backtick            # toggle workspace
# Keep workflow context in separate workspace
```

### Integration with Other Tools

**With vim/neovim:**
- Use `:terminal` to open pane in vim
- Use `:edit TERM://herdr-pane` to edit pane output

**With fzf:**
- `prefix+ctrl+p` uses fzf for pane selection
- Bind custom commands: `[[keys.command]]` with `type = "popup"`

**With lazygit:**
- `prefix+g` opens lazygit in 80% popup
- Changes reflect in background pane

### Performance

Tab renaming is **event-driven** (not polling):
- Zero CPU when idle
- Updates only on actual state changes
- ~1ms latency on tab switch
- No impact on herdr UI responsiveness

## Related Documentation

- **[TAB_RENAMING.md](./TAB_RENAMING.md)** — Complete tab renaming guide
  - Implementation details
  - Migration for other machines
  - Customization examples
  
- **[config.toml](./config.toml)** — Full configuration with comments

- **Official Resources:**
  - [Herdr Documentation](https://herdr.dev)
  - [Socket API Reference](https://herdr.dev/socket-api.mdx)
  - [CLI Reference](https://herdr.dev/cli-reference.mdx)

## Version Info

- **Herdr**: 0.9.5+
- **Config format**: Latest (auto-upgrades on startup)
- **Compatible shells**: Fish, Zsh, Bash, POSIX sh
- **Platforms**: Linux, macOS, Windows (WSL2)

## Customization

### Add Custom Keybinding

Edit `config.toml`:

```toml
[[keys.command]]
key = "prefix+ctrl+x"
type = "shell"
command = "echo 'my custom command'"
description = "my custom action"
```

### Change Tab Display Format

Edit `auto_rename_tabs_event_driven.sh`, function `rename_tab()`:

```bash
# Current: "number process dir"
# Change to only process:
local label="$process"

# Or full path:
local label="$tab_number $(get_cwd "$tab_id")"
```

### Add New Workspace Shortcut

Add to `config.toml`:

```toml
[[keys.command]]
key = "prefix+ctrl+w"
type = "shell"
command = "herdr workspace create --label work"
description = "create work workspace"
```

## Support

For issues:
1. Check `herdr config check` output
2. Review `~/.config/herdr/herdr-server.log`
3. See [Herdr Troubleshooting](https://herdr.dev/troubleshooting.mdx)
4. Run `herdr --skill` for detailed help

## License

This configuration is tracked in a personal dotfiles repo. Feel free to adapt for your own use.

---

**Last updated**: 2026-12-13  
**Herdr version**: 0.9.5  
**Config style**: Modular, well-commented, production-ready
