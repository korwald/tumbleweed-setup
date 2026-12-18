# openSUSE Tumbleweed post-install

My personal setup for turning a clean openSUSE Tumbleweed installation into
a GNOME desktop with Fish, development tools and Catppuccin Mocha dotfiles.

> [!WARNING]
> Setup changes system settings, replaces [selected configuration files](#dotfiles)
> and **reboots automatically** on success. Back up any files you want to keep.

## 📋 Requirements

- A clean openSUSE Tumbleweed x86_64 installation **without a graphical environment**.
- Working GPU drivers. Setup does not install them.
- A regular user with `sudo` access and an internet connection.
- Snapper with a working `root` configuration and a `/home` subvolume
  that supports snapshots. Setup creates the `user` configuration if absent.
- The standard Tumbleweed OSS and Non-OSS repositories enabled.

## 🚀 Installation

Run these commands as the user who will log in to GNOME. Run `setup.sh`
without arguments or `sudo`; it requests elevated privileges when needed.

```sh
sudo zypper install git tar
git clone https://github.com/korwald/tumbleweed-setup.git
cd tumbleweed-setup
sh setup.sh
```

Before requesting `sudo`, [setup.sh](setup.sh) checks the user, distribution,
architecture, required commands and project integrity. It checks tools installed
during setup before using them. If a step fails, setup stops before the reboot.
Changes already made are not rolled back automatically.

## Installation stages

1. **Snapshots** — Create Snapper snapshots of `/home` and `/` and print their IDs.
2. **Repositories** — Refresh Zypper repository metadata.
3. **System packages** — Install GNOME, GDM, Firefox ESR, Fish, kitty, Zed,
   OpenCode with Tree-sitter support, development tools, Docker, Podman and QEMU.
4. **[Multimedia codecs](modules/codecs/)** — Add Packman Essentials if needed
   and allow vendor changes only for selected codec packages.
5. **[Flatpak](modules/flatpak/)** — Install Extension Manager, Bazaar, Flatseal,
   Loupe, Refine and Warehouse system-wide from Flathub. Grant Flatpak apps
   read-only access to the user's GTK 4 configuration.
6. **System configuration** — Apply [Firefox ESR policies](modules/firefox/),
   set Fish as the user's login shell and add the user to `docker` and `kvm`.
   Enable GDM, NetworkManager, Bluetooth and Docker, and boot into graphical mode.
7. **[Homebrew](modules/homebrew/)** — Install Android CLI and mise as the
   invoking user. Configure `/etc/environment` so system executables take
   precedence over Homebrew's `bin` and `sbin` in new sessions.
8. **[Appearance](modules/appearance/)** — Install Bibata Modern Ice cursors,
   Geist and Victor Mono Nerd Font. Compile system-wide GNOME defaults for
   dark mode, Papirus-Dark icons, fonts and shell behavior. Existing user
   preferences take precedence over these defaults.
9. **[Dotfiles](modules/dotfiles/)** — Update XDG user directories and copy
   the selected configuration files into the invoking user's `~/.config`.

## Dotfiles

The [dotfiles installer](modules/dotfiles/install.sh) uses
[Catppuccin Mocha](https://catppuccin.com) where supported. It replaces only
these files, leaving other files in the same directories intact:

- `~/.config/fish/config.fish`
- `~/.config/starship.toml`
- `~/.config/fastfetch/config.jsonc`
- `~/.config/kitty/kitty.conf`
- `~/.config/kitty/themes/catppuccin-mocha.conf`
- `~/.config/zed/settings.json`
- `~/.config/gtk-4.0/gtk.css`

## Project integrity

Setup compares the SHA-256 of a reproducible GNU tar archive of `modules/`
and `setup.sh` with `expected_sha256` in `setup.sh`. It creates the archive
in `/tmp` and removes it after the check. The archived copy of `setup.sh`
has the reference digest blanked out so updating the digest does not change it.

If the checksums differ, setup prints both values and stops. For an unmodified
installation, start from a fresh clone. When preparing a release, review all
changes under `modules/` and in `setup.sh` before updating `expected_sha256`
with the reported actual digest. Test the release from a fresh clone in a
disposable Tumbleweed VM.

## 📄 License

Licensed under the [Apache License 2.0](LICENSE).
