set -g fish_greeting

fish_add_path --append --path \
    "$HOME/Android/Sdk/platform-tools" \
    "$HOME/Android/Sdk/emulator" \
    "$HOME/Android/Sdk/cmdline-tools/latest/bin" \
    "$HOME/Android/Sdk/build-tools/37.0.0"

if status is-interactive
    if set -q HOMEBREW_PREFIX
        for dir in "$HOMEBREW_PREFIX/share/fish/completions" "$HOMEBREW_PREFIX/share/fish/vendor_completions.d"
            if test -d "$dir"; and not contains -- "$dir" $fish_complete_path
                set -ga fish_complete_path "$dir"
            end
        end
    end

    if not functions -q mise
        mise activate fish | source
    end
    starship init fish | source
end
