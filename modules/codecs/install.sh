#!/bin/sh
set -eu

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
