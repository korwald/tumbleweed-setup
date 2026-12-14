set -l prefix /home/linuxbrew/.linuxbrew
if status is-interactive; and test (id -u) != 0; and test -w "$prefix"; and test -x "$prefix/bin/brew"
    "$prefix/bin/brew" shellenv fish | source
    fish_add_path --move --append --path "$prefix/bin" "$prefix/sbin"

    for dir in "$prefix/share/fish/completions" "$prefix/share/fish/vendor_completions.d"
        if test -d "$dir"; and not contains -- "$dir" $fish_complete_path
            set -ga fish_complete_path "$dir"
        end
    end
end
