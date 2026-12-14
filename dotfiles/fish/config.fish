set -g fish_greeting

fish_add_path --append --path \
    "$HOME/Android/Sdk/platform-tools" \
    "$HOME/Android/Sdk/emulator" \
    "$HOME/Android/Sdk/cmdline-tools/latest/bin" \
    "$HOME/Android/Sdk/build-tools/37.0.0"

if status is-interactive
    if not functions -q mise
        mise activate fish | source
    end
    starship init fish | source
end
