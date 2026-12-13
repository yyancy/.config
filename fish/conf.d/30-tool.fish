if type -q mise
    mise activate fish | source
end

starship init fish | source
# enable TransientPrompt
enable_transience

zoxide init fish | source
atuin init fish | source

# Start herdr auto-rename tabs daemon (event-driven, more efficient than polling)
if type -q herdr
    # Start the event-driven daemon if not already running
    pgrep -f 'bash.*auto_rename_tabs.*event' >/dev/null 2>&1 || \
        bash ~/.config/herdr/auto_rename_tabs_event_driven.sh >/dev/null 2>&1 &
end
