if type -q mise
    mise activate fish | source
end

starship init fish | source
# enable TransientPrompt
enable_transience

zoxide init fish | source
atuin init fish | source

# Start herdr auto-rename tabs daemon
if type -q herdr
    # Start the auto-rename daemon if not already running
    pgrep -f 'bash.*auto_rename_tabs.sh' >/dev/null 2>&1 || \
        bash ~/.config/herdr/auto_rename_tabs.sh >/dev/null 2>&1 &
end
