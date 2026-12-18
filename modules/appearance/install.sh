#!/bin/sh
set -eu

script_dir=$(CDPATH='' cd "$(dirname "$0")" && pwd)
fonts_dir=/usr/local/share/fonts

sudo tar --no-same-owner -xJf "$script_dir/cursors/bibata-modern-ice.tar.xz" -C /usr/share/icons
for family in geist victor-mono-nerd-font; do
    sudo install -d -m 0755 "$fonts_dir/$family"
    sudo tar --no-same-owner -xJf "$script_dir/fonts/$family.tar.xz" -C "$fonts_dir/$family"
done
sudo fc-cache -f "$fonts_dir"

schemas_dir=/usr/share/glib-2.0/schemas
sudo install -m644 "$script_dir/90-tumbleweed-setup.gschema.override" "$schemas_dir/"
sudo glib-compile-schemas --strict "$schemas_dir"
