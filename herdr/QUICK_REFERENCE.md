# Herdr Quick Reference

**Prefix**: `Ctrl+a`

## Most Common (Learn These First)

| Shortcut | Action |
|----------|--------|
| `prefix+s` | Workspace picker |
| `prefix+[` / `]` | Previous / next workspace |
| `prefix+ctrl+h` / `l` | Previous / next tab |
| `alt+1-9` | Switch/create tab 1-9 |
| `` alt+` `` | Toggle last two tabs |
| `alt+h/j/k/l` | Focus pane (left/down/up/right) |
| `ctrl+h/j/k/l` | Focus pane (left/down/up/right); passed to vim/fzf |
| `prefix+-` | Split horizontal (top/bottom) |
| `prefix+\|` | Split vertical (left/right) |
| `alt+z` / `prefix+z` | Zoom pane (toggle) |
| `prefix+x` | Close pane |

## Workspaces

| Shortcut | Action |
|----------|--------|
| `prefix+ctrl+c` | New workspace |
| `prefix+s` | Workspace picker |
| `prefix+[` | Previous workspace |
| `prefix+]` | Next workspace |
| `prefix+backtick` | Toggle last workspace |
| `prefix+ctrl+1-9` | Go to workspace 1-9 |

## Tabs

| Shortcut | Action |
|----------|--------|
| `alt+1-9` | Switch to tab (or create) |
| `alt+shift+1-9` | Move pane to tab 1-9 |
| `prefix+ctrl+h` | Previous tab |
| `prefix+ctrl+l` | Next tab |
| `prefix+ctrl+c` | New workspace (with tab) |

## Panes

| Shortcut | Action |
|----------|--------|
| `alt+h/j/k/l` | Focus pane (vim-style) |
| `ctrl+h/j/k/l` | Focus pane (vim-style); passed to vim/fzf |
| `prefix+h/j/k/l` | Focus pane (vim-style) |
| `prefix+right` | Focus right pane |
| `prefix+l` | Focus last pane |
| `prefix+-` | Split horizontal |
| `prefix+\|` | Split vertical |
| `prefix+shift+h/j/k/l` | Resize pane |
| `alt+z` / `prefix+z` | Zoom / unzoom |
| `prefix+x` | Close pane |
| `prefix+e` | Edit scrollback |

## Utilities

| Shortcut | Action |
|----------|--------|
| `prefix+g` | Lazygit popup |
| `prefix+ctrl+p` | Fuzzy pane picker |
| `prefix+ctrl+f` | Goto menu |
| `prefix+r` | Reload config |
| `prefix+shift+r` | Resize mode |
| `prefix+?` | Keybinding help |

## CLI Commands

```bash
# Create workspace
herdr workspace create --label work

# List workspaces
herdr workspace list

# List tabs
herdr tab list

# List panes
herdr pane list

# Focus pane
herdr pane focus w1:p1

# Rename tab
herdr tab rename w1:t1 "mytab"

# Split pane
herdr pane split w1:p1 --direction right

# Zoom pane
herdr pane zoom w1:p1 --mode on

# View config
herdr config check

# Reload config
herdr server reload-config
```

## Tab Display Format

Tabs auto-rename to: `number [process] [directory]`

Examples:
- `1 .config` — inactive dir
- `2 claude herdr` — agent + dir
- `3 nvim fish` — editor + dir

Event-driven (not polling) → zero CPU overhead

## Tips

- **Faster nav**: Learn `alt+hjkl` for pane focus (no prefix needed)
- **Tab jumping**: `alt+1-9` to quickly switch/create tabs
- **Layout toggle**: `prefix+backtick` to switch between workspaces
- **Smooth splits**: `prefix+-` / `prefix+\|` auto-retain cwd

## Setup

**New machine?**
```bash
git clone ~/.config
zsh  # or fish - auto-enables tab renaming
```

**Manual setup?**
```bash
bash ~/.config/herdr/setup_herdr_tab_renaming.sh
```

## See Also

- **README.md** — Full feature overview
- **TAB_RENAMING.md** — Tab auto-renaming details
- **config.toml** — All settings + comments
