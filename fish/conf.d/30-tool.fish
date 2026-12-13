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
    if test -f ~/.config/shell/core/herdr_auto_rename.sh
        source ~/.config/shell/core/herdr_auto_rename.sh
    end
end
