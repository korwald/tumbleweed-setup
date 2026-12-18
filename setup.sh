#!/bin/sh
set -eu

if [ "$#" -ne 0 ]; then
    echo "Usage: sh $0" >&2
    exit 1
fi

require_commands() {
    missing=''
    for program do
        if ! command -v "$program" >/dev/null 2>&1; then
            missing="$missing $program"
        fi
    done
    if [ -n "$missing" ]; then
        printf 'Missing required commands:%s\n' "$missing" >&2
        exit 1
    fi
}

require_commands id uname dirname mktemp sed tar sha256sum rm sh sleep sudo /usr/bin/true \
    zypper git install touch sync systemctl
# Administrative commands may be outside the login user's PATH.
PATH="$PATH:/usr/sbin:/sbin" require_commands snapper usermod

if [ "$(id -u)" -eq 0 ]; then
    echo 'Run this script as a regular user without sudo.' >&2
    exit 1
fi

. /etc/os-release
if [ "${ID-}" != opensuse-tumbleweed ]; then
    echo 'This script requires openSUSE Tumbleweed.' >&2
    exit 1
fi

if [ "$(uname -m)" != x86_64 ]; then
    echo 'This script requires x86_64.' >&2
    exit 1
fi

script_dir=$(CDPATH='' cd "$(dirname "$0")" && pwd)
expected_sha256=9c8eee147612dd6bbc804cd08fad229e3de0a2d66dd9151dd83edd6ab2949254

(
    export LC_ALL=C TAR_OPTIONS=''
    work_dir=$(mktemp -d /tmp/tumbleweed-setup.XXXXXXXXXX)
    trap 'rm -rf "$work_dir"' EXIT
    trap 'exit 1' HUP INT TERM

    # Exclude only the reference digest from its own input.
    sed 's/^expected_sha256=[0-9a-f]*$/expected_sha256=/' "$script_dir/setup.sh" > "$work_dir/setup.sh"
    tar --create --file="$work_dir/project.tar" --format=gnu --sort=name \
        --mtime=@0 --owner=0 --group=0 --numeric-owner --mode=0644 --hard-dereference \
        -C "$script_dir" modules -C "$work_dir" setup.sh
    actual_sha256=$(sha256sum "$work_dir/project.tar")
    actual_sha256=${actual_sha256%% *}

    if [ "$actual_sha256" != "$expected_sha256" ]; then
        printf 'Expected SHA-256 checksum: %s\n' "$expected_sha256" >&2
        printf 'Actual SHA-256 checksum: %s\n' "$actual_sha256" >&2
        exit 1
    fi
)

sudo -k
sudo -v
while sleep 180; do
    sudo -n true || exit
done &
keepalive_pid=$!
trap 'kill "$keepalive_pid" 2>/dev/null || true' EXIT
trap 'exit 1' HUP INT TERM

echo '[1/9] Creating system snapshots...'
if [ ! -f /etc/snapper/configs/user ]; then
    sudo snapper -c user create-config /home
fi
sudo snapper -c user create --description 'Before GNOME setup (user)' --print-number
sudo snapper -c root create --description 'Before GNOME setup' --print-number

echo '[2/9] Refreshing repositories...'
sudo zypper --non-interactive refresh

echo '[3/9] Installing system packages...'
sudo zypper --non-interactive install --no-recommends --auto-agree-with-licenses \
    gdm-systemd gnome-shell gnome-session gnome-shell-calendar gnome-backgrounds \
    gnome-control-center-users gnome-control-center-color gnome-control-center-goa \
    gnome-keyring-pam gnome-bluetooth ibus glib2-tools \
    accountsservice upower power-profiles-daemon Mesa-dri adwaita-icon-theme \
    nautilus sushi gnome-shell-search-provider-nautilus udisks2 gvfs-fuse gvfs-backend-samba \
    gvfs-backend-goa gvfs-backend-gphoto gvfs-backend-afc ffmpegthumbnailer \
    xdg-utils xdg-user-dirs-gtk xdg-desktop-portal-gnome xdg-desktop-portal-gtk \
    NetworkManager NetworkManager-bluetooth \
    pipewire-pulseaudio pipewire-alsa wireplumber alsa-ucm-conf sound-theme-freedesktop \
    gdm-lang gnome-shell-lang gnome-session-lang mutter-lang gnome-settings-daemon-lang \
    gnome-control-center-lang gnome-keyring-lang gnome-online-accounts-lang \
    gnome-bluetooth-lang nautilus-lang gvfs-lang \
    glib2-lang gtk3-lang gtk4-lang libadwaita-lang gsettings-desktop-schemas-lang \
    firefox-esr firefox-esr-branding-upstream \
    kitty kitty-shell-integration kitty-terminfo fish 7zip papirus-icon-theme zed \
    bat-fish-completion curl-fish-completion docker-fish-completion eza-fish-completion \
    fastfetch-fish-completion fd-fish-completion fzf-fish-integration ripgrep-fish-completion \
    skopeo-fish-completion wl-clipboard-fish-completion \
    fd ripgrep jq wl-clipboard libnotify-tools yt-dlp libva-utils \
    bash bash-completion curl tar gzip xz file procps gawk \
    unzip zip rsync wget usbutils android-udev-rules pciutils lsof strace tree bind-utils socat nmap \
    gcc gcc-c++ make cmake ninja pkgconf-pkg-config glibc-devel rustup \
    podman skopeo docker docker-compose firecracker \
    qemu-headless qemu-tools qemu-ui-curses qemu-audio-pipewire swtpm \
    qemu-hw-display-virtio-vga qemu-hw-usb-host qemu-hw-usb-redirect qemu-hw-usb-smartcard \
    qemu-block-ssh qemu-block-iscsi qemu-block-rbd qemu-block-dmg \
    fastfetch bat zoxide fzf starship nvtop btop exiftool ImageMagick eza \
    fontconfig adwaita-fonts liberation-fonts jetbrains-mono-fonts \
    google-noto-sans-fonts google-noto-serif-fonts google-noto-coloremoji-fonts \
    google-noto-sans-symbols-fonts google-noto-sans-symbols2-fonts google-noto-sans-math-fonts \
    google-noto-sans-arabic-fonts google-noto-sans-hebrew-fonts \
    google-noto-sans-devanagari-fonts google-noto-sans-thai-fonts \
    google-noto-sans-cjk-fonts google-noto-serif-sc-fonts google-noto-serif-tc-fonts \
    google-noto-serif-jp-fonts google-noto-serif-kr-fonts \
    opencode tree-sitter \
    tree-sitter-bash-queries tree-sitter-bash-wasm \
    tree-sitter-c-queries tree-sitter-c-wasm \
    tree-sitter-cpp-queries tree-sitter-cpp-wasm \
    tree-sitter-css-queries tree-sitter-css-wasm \
    tree-sitter-diff-queries tree-sitter-diff-wasm \
    tree-sitter-go-queries tree-sitter-go-wasm \
    tree-sitter-java-queries tree-sitter-java-wasm \
    tree-sitter-json-queries tree-sitter-json-wasm \
    tree-sitter-kotlin tree-sitter-kotlin-wasm \
    tree-sitter-python-queries tree-sitter-python-wasm \
    tree-sitter-rust-queries tree-sitter-rust-wasm \
    tree-sitter-toml-queries tree-sitter-toml-wasm \
    tree-sitter-xml-queries tree-sitter-xml-wasm \
    tree-sitter-yaml-queries tree-sitter-yaml-wasm

require_commands /bin/bash curl file gawk gzip xz /usr/bin/fish fc-cache \
    glib-compile-schemas xdg-user-dirs-update

echo '[4/9] Installing multimedia codecs...'
sh "$script_dir/modules/codecs/install.sh"

echo '[5/9] Installing Flatpak applications...'
sh "$script_dir/modules/flatpak/install.sh"

echo '[6/9] Configuring system...'
sh "$script_dir/modules/firefox/install.sh"
sudo usermod -aG docker,kvm -s /usr/bin/fish "$(id -un)"
sudo systemctl enable --force gdm.service
sudo systemctl enable NetworkManager.service bluetooth.service docker.service
sudo systemctl set-default graphical.target

echo '[7/9] Configuring Homebrew and installing packages...'
sh "$script_dir/modules/homebrew/install.sh"

echo '[8/9] Configuring appearance...'
sh "$script_dir/modules/appearance/install.sh"

echo '[9/9] Configuring dotfiles...'
xdg-user-dirs-update
sh "$script_dir/modules/dotfiles/install.sh"

sudo sync
sudo systemctl reboot
