#!/usr/bin/env bash
#
# Install packages that ublue-os/main used to provide on top of the
# Fedora atomic desktop preview images.
#
# Mirrors the packages from ublue-os/main packages.json that Bazzite does
# not already install itself. Packages Bazzite already covers are skipped:
#   htop (btop instead), vim, lshw, openrgb-udev-rules, zstd,
#   google-noto-sans-cjk-fonts, and the kernel/akmods stacks.
#
# Requires: BASE_IMAGE_NAME set to 'silverblue' (GNOME) or 'kinoite' (KDE).
#
set -xeuo pipefail

echo "::group::Install main-parity packages"
trap 'echo "::endgroup::"' EXIT

# -- Install common packages --
# Packages needed on all Bazzite variants.
echo "==> Installing common packages..."
dnf5 -y install \
    fdk-aac \
    libfdk-aac \
    ffmpeg \
    ffmpeg-libs \
    libavcodec \
    heif-pixbuf-loader \
    libheif \
    libcamera \
    libcamera-gstreamer \
    libcamera-ipa \
    libcamera-tools \
    pipewire-plugin-libcamera \
    pipewire-libs-extra \
    alsa-firmware \
    libratbag-ratbagd \
    oversteer-udev \
    solaar-udev \
    nvme-cli \
    smartmontools \
    powerstat \
    nvtop \
    pam-u2f \
    pamu2fcfg \
    pam_yubico \
    yubikey-manager \
    usbmuxd \
    libimobiledevice-utils \
    apr \
    apr-util \
    flatpak-spawn \
    fuse \
    fzf \
    grub2-tools-extra \
    net-tools \
    squashfs-tools \
    symlinks \
    tcpdump \
    tmux \
    traceroute \
    wireguard-tools \
    wl-clipboard \
    xhost \
    xorg-x11-xauth \
    google-noto-sans-balinese-fonts \
    google-noto-sans-egyptian-hieroglyphs-fonts \
    google-noto-sans-javanese-fonts \
    google-noto-sans-sundanese-fonts

# -- Install media/GPU verification packages --
# VERIFY: Bazzite installs openssl3-libs instead of openssl; confirm the
# stack is equivalent on F45 before dropping this. intel-vaapi-driver may be
# superseded by terra-mesa; confirm before dropping this.
echo "==> Installing media/GPU verification packages..."
dnf5 -y install \
    openssl \
    intel-vaapi-driver

# -- Install GNOME (silverblue) packages --
# ffmpegthumbnailer is GNOME-only; main excludes it on KDE.
echo "==> Installing GNOME packages for '${BASE_IMAGE_NAME}'..."
if [[ "${BASE_IMAGE_NAME}" == "silverblue" ]]; then
    dnf5 -y install \
        adw-gtk3-theme \
        gvfs-nfs \
        ibus-unikey \
        ffmpegthumbnailer
fi

# -- Install KDE (kinoite) packages --
echo "==> Installing KDE packages for '${BASE_IMAGE_NAME}'..."
if [[ "${BASE_IMAGE_NAME}" == "kinoite" ]]; then
    dnf5 -y install \
        icoutils \
        kate \
        ksshaskpass \
        plasma-browser-integration
fi
