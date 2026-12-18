#!/bin/sh
set -eu

script_dir=$(CDPATH='' cd "$(dirname "$0")" && pwd)

copy_config() {
    install -Dm644 "$script_dir/$1" "$2"
}

copy_config fish/config.fish "$HOME/.config/fish/config.fish"
copy_config starship/starship.toml "$HOME/.config/starship.toml"
copy_config fastfetch/config.jsonc "$HOME/.config/fastfetch/config.jsonc"
copy_config kitty/kitty.conf "$HOME/.config/kitty/kitty.conf"
copy_config kitty/themes/catppuccin-mocha.conf "$HOME/.config/kitty/themes/catppuccin-mocha.conf"
copy_config zed/settings.json "$HOME/.config/zed/settings.json"
copy_config gtk-4.0/gtk.css "$HOME/.config/gtk-4.0/gtk.css"
