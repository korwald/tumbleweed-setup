#!/bin/sh
set -eu

if [ "$#" -ne 0 ]; then
    echo "Usage: sh $0" >&2
    exit 1
fi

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
for file in settings/firefox/policies.json settings/firefox/network-permissions.js \
    settings/homebrew/profile.sh settings/homebrew/homebrew.fish \
    dotfiles/install.sh \
    dotfiles/fish/config.fish dotfiles/starship/starship.toml \
    dotfiles/fastfetch/config.jsonc dotfiles/kitty/kitty.conf \
    dotfiles/kitty/themes/mocha.conf dotfiles/zed/settings.json \
    dotfiles/gtk-4.0/gtk.css
do
    if [ ! -f "$script_dir/$file" ] || [ ! -r "$script_dir/$file" ]; then
        echo "Missing or unreadable project file: $file" >&2
        exit 1
    fi
done

sudo -k
sudo -v
while sleep 180; do
    sudo -n true || exit
done &
keepalive_pid=$!
trap 'kill "$keepalive_pid" 2>/dev/null || true' EXIT
trap 'exit 1' HUP INT TERM

echo '[1/8] Creating system snapshots...'
if [ ! -f /etc/snapper/configs/user ]; then
    sudo snapper -c user create-config /home
fi
sudo snapper -c user create --description 'Before GNOME setup (user)' --print-number
sudo snapper -c root create --description 'Before GNOME setup' --print-number

echo '[2/8] Refreshing repositories...'
sudo zypper --non-interactive refresh

echo '[3/8] Installing system packages...'
sudo zypper --non-interactive install --no-recommends --auto-agree-with-licenses \
    gdm-systemd gnome-shell gnome-session gnome-shell-calendar gnome-backgrounds \
    gnome-control-center-users gnome-control-center-color gnome-control-center-goa \
    gnome-keyring-pam gnome-bluetooth ibus dbus-1-daemon \
    accountsservice upower power-profiles-daemon Mesa-dri adwaita-icon-theme \
    nautilus gnome-shell-search-provider-nautilus udisks2 gvfs-fuse gvfs-backend-samba \
    gvfs-backend-goa gvfs-backend-gphoto gvfs-backend-afc ffmpegthumbnailer \
    xdg-utils xdg-user-dirs-gtk xdg-desktop-portal-gnome xdg-desktop-portal-gtk \
    NetworkManager NetworkManager-bluetooth \
    pipewire-pulseaudio pipewire-alsa wireplumber alsa-ucm-conf sound-theme-freedesktop \
    gdm-lang gnome-shell-lang gnome-session-lang mutter-lang gnome-settings-daemon-lang \
    gnome-control-center-lang gnome-keyring-lang gnome-online-accounts-lang \
    gnome-bluetooth-lang nautilus-lang gvfs-lang \
    glib2-lang gtk3-lang gtk4-lang libadwaita-lang gsettings-desktop-schemas-lang \
    firefox-esr firefox-esr-branding-upstream \
    kitty fish 7zip papirus-icon-theme zed opencode \
    ripgrep jq wl-clipboard yt-dlp libva-utils bash bash-completion curl tar gzip xz file procps gawk \
    unzip zip rsync wget usbutils pciutils lsof strace tree bind-utils socat \
    gcc gcc-c++ make cmake ninja pkgconf-pkg-config glibc-devel \
    podman docker docker-compose firecracker \
    qemu-headless qemu-tools qemu-ui-curses qemu-audio-pipewire swtpm \
    qemu-hw-display-virtio-vga qemu-hw-usb-host qemu-hw-usb-redirect qemu-hw-usb-smartcard \
    qemu-block-ssh qemu-block-iscsi qemu-block-rbd qemu-block-dmg \
    fastfetch bat zoxide fzf starship nvtop btop exiftool ImageMagick eza \
    adwaita-fonts liberation-fonts \
    google-noto-sans-fonts google-noto-serif-fonts google-noto-coloremoji-fonts \
    google-noto-sans-symbols-fonts google-noto-sans-symbols2-fonts google-noto-sans-math-fonts \
    google-noto-sans-arabic-fonts google-noto-sans-hebrew-fonts \
    google-noto-sans-devanagari-fonts google-noto-sans-thai-fonts \
    google-noto-sans-cjk-fonts google-noto-serif-sc-fonts google-noto-serif-tc-fonts \
    google-noto-serif-jp-fonts google-noto-serif-kr-fonts

echo '[4/8] Installing multimedia codecs...'
if ! zypper repos packman-essentials >/dev/null 2>&1; then
    sudo zypper --non-interactive addrepo --refresh --priority 90 \
        https://ftp.gwdg.de/pub/linux/misc/packman/suse/openSUSE_Tumbleweed/Essentials/ packman-essentials
    sudo zypper --non-interactive --gpg-auto-import-keys refresh packman-essentials
fi
sudo zypper --non-interactive install --no-recommends --allow-vendor-change \
    packman-essentials:ffmpeg packman-essentials:libavcodec62 \
    gstreamer-plugins-good gstreamer-plugins-libav \
    gstreamer-plugins-bad-codecs gstreamer-plugins-ugly-codecs \
    libheif-HEIF libheif-dav1d gdk-pixbuf-loader-libheif

echo '[5/8] Installing Flatpak applications...'
sudo zypper --non-interactive install --recommends flatpak flatpak-remote-flathub
sudo flatpak install --system --noninteractive flathub \
    com.mattjakeman.ExtensionManager \
    io.github.kolunmi.Bazaar \
    com.github.tchx84.Flatseal \
    org.gnome.Loupe \
    page.tesk.Refine \
    io.github.flattool.Warehouse
sudo flatpak override --system --filesystem=xdg-config/gtk-4.0:ro

echo '[6/8] Configuring system...'
sudo install -Dm644 "$script_dir/settings/firefox/policies.json" /etc/firefox/policies/policies.json
sudo install -m644 "$script_dir/settings/firefox/network-permissions.js" /usr/lib64/firefox-esr/browser/defaults/preferences/
sudo usermod -aG docker,kvm -s /usr/bin/fish "$(id -un)"
sudo systemctl enable --force gdm.service
sudo systemctl enable NetworkManager.service bluetooth.service docker.service
sudo systemctl set-default graphical.target

echo '[7/8] Configuring Homebrew...'
if [ ! -d /home/linuxbrew/.linuxbrew ]; then
    sudo install -d -o "$(id -u)" -g "$(id -g)" -m 0755 /home/linuxbrew/.linuxbrew
fi

sudo install -Dm644 "$script_dir/settings/homebrew/profile.sh" /etc/profile.d/homebrew.sh
sudo install -Dm644 "$script_dir/settings/homebrew/homebrew.fish" /etc/fish/conf.d/homebrew.fish

if [ ! -x /home/linuxbrew/.linuxbrew/bin/brew ]; then
    installer=$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)
    NONINTERACTIVE=1 HOMEBREW_NO_SUDO=1 /bin/bash -c "$installer" </dev/null
fi

eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv bash)"
brew install --cask android-cli font-victor-mono-nerd-font font-geist
brew install mise
if [ ! -L /home/linuxbrew/.linuxbrew/etc/bash_completion.d/brew ]; then
    brew completions link
fi

echo '[8/8] Applying user settings...'
dbus-run-session -- sh -ec '
gsettings set org.gnome.desktop.interface color-scheme prefer-dark
gsettings set org.gnome.desktop.interface icon-theme Papirus-Dark
gsettings set org.gnome.mutter check-alive-timeout 0
gsettings set org.gnome.shell always-show-log-out true
'
xdg-user-dirs-update
sh "$script_dir/dotfiles/install.sh"

sudo systemctl reboot
