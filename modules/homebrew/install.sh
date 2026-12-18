#!/bin/sh
set -eu

script_dir=$(CDPATH='' cd "$(dirname "$0")" && pwd)
prefix=/home/linuxbrew/.linuxbrew
if [ ! -d "$prefix" ]; then
    sudo install -d -o "$(id -u)" -g "$(id -g)" -m 0755 "$prefix"
fi

if [ ! -x "$prefix/bin/brew" ]; then
    installer=$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)
    NONINTERACTIVE=1 HOMEBREW_NO_SUDO=1 /bin/bash -c "$installer" </dev/null
    if [ ! -x "$prefix/bin/brew" ]; then
        echo "Missing required command: $prefix/bin/brew" >&2
        exit 1
    fi
fi

sudo touch /etc/environment
sudo gawk -i inplace -v prefix="$prefix" -f "$script_dir/environment.awk" /etc/environment

"$prefix/bin/brew" install --cask android-cli
"$prefix/bin/brew" install mise
