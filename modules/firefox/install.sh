#!/bin/sh
set -eu

script_dir=$(CDPATH='' cd "$(dirname "$0")" && pwd)
sudo install -Dm644 "$script_dir/policies.json" /etc/firefox/policies/policies.json
sudo install -Dm644 "$script_dir/network-permissions.js" \
    /usr/lib64/firefox-esr/browser/defaults/preferences/network-permissions.js
