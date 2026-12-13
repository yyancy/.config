if type -q mise
    mise activate fish | source
end

starship init fish | source
# enable TransientPrompt
enable_transience

zoxide init fish | source
atuin init fish | source

# Herdr auto-rename tabs (event-driven daemon)
if type -q herdr
    pgrep -f 'bash.*auto_rename_tabs.*event' >/dev/null 2>&1
    or bash ~/.config/herdr/auto_rename_tabs_event_driven.sh >/dev/null 2>&1 &
end
