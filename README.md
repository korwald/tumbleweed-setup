# openSUSE Tumbleweed post-install

My personal post-install scripts for openSUSE Tumbleweed.

> [!WARNING]
> These scripts are made for my own machine. Use them at your own risk. I am not responsible for any damage to your system or data.

## ✨ What it does

Turns a clean Tumbleweed installation into a ready-to-use desktop:

- Snapper snapshots before any changes
- Minimal GNOME desktop and system packages
- Multimedia codecs
- Flatpak apps from Flathub
- Homebrew with fonts and tools
- Dotfiles

## 📋 Requirements

- A clean openSUSE Tumbleweed x86_64 installation **without a graphical environment**
- A regular user with `sudo` access

> [!IMPORTANT]
> Make sure your GPU drivers are already installed. The script does not install them.

## 🚀 Installation

```sh
sudo zypper install git
git clone https://github.com/korwald/tumbleweed-setup.git
cd tumbleweed-setup
sh setup.sh
```

Run the script as a regular user, not as root. The system reboots when the script finishes.

## 🎨 Dotfiles

Themed with [Catppuccin Mocha](https://catppuccin.com) where possible.

- fish
- Starship
- fastfetch
- kitty
- Zed
- GTK4

## 📄 License

Licensed under the [Apache License 2.0](LICENSE).
