#!/bin/sh
set -eu

sudo zypper --non-interactive install --recommends flatpak flatpak-remote-flathub
if ! command -v flatpak >/dev/null 2>&1; then
    echo 'Missing required command: flatpak' >&2
    exit 1
fi

sudo flatpak install --system --noninteractive flathub \
    com.mattjakeman.ExtensionManager \
    io.github.kolunmi.Bazaar \
    com.github.tchx84.Flatseal \
    org.gnome.Loupe \
    page.tesk.Refine \
    io.github.flattool.Warehouse
sudo flatpak override --system --filesystem=xdg-config/gtk-4.0:ro
