#!/usr/bin/env bash
#
# Apply the system behaviors that ublue-os/main performed which are not
# yet replicated elsewhere in the Bazzite build.
#
# Run this after the coprs are enabled (bazzite/04-initialize.sh) and
# BEFORE the final system_files/overrides copy in bazzite/build.sh, since
# the flatpak unit rename hands off to the replacement unit shipped in
# system_files/overrides.
#
set -xeuo pipefail

echo "::group::Apply main-parity behaviors"
trap 'echo "::endgroup::"' EXIT

# -- Remove chsh/lchsh --
# The preview base ships these; main removes them (same as main/Containerfile).
echo "==> Removing chsh and lchsh..."
rm -f /usr/bin/chsh /usr/bin/lchsh

# -- Make container policy persistent --
# Move the podman-shipped policy.json to /etc so it stays editable across
# rebases. VERIFY this is still wanted before cutting over.
echo "==> Relocating containers policy.json..."
if [[ -f /usr/etc/containers/policy.json ]]; then
    mkdir -p /etc/containers
    mv /usr/etc/containers/policy.json /etc/containers/policy.json
fi

# -- Rename Fedora's flatpak repo service --
# Fedora's original unit adds only the Fedora remotes; rename it so the
# Bazzite replacement unit (flatpak-add-fedora-repos.service, copied from
# system_files/overrides at the end of the build) takes over instead of
# both units coexisting.
echo "==> Renaming flatpak-add-flathub-repos.service..."
FLATPAK_UNIT=/usr/lib/systemd/system/flatpak-add-flathub-repos.service
if [[ -f "${FLATPAK_UNIT}" ]]; then
    mv -f "${FLATPAK_UNIT}" \
        /usr/lib/systemd/system/flatpak-add-fedora-repos.service
fi

# -- Install sulogin force generator --
# Use CoreOS' generator for emergency/rescue boot; finalize.sh assigns it
# a chunk attribute and expects it to exist.
# See: https://github.com/ublue-os/main/issues/653
echo "==> Installing coreos-sulogin-force-generator..."
SULOGIN_GENERATOR=/usr/lib/systemd/system-generators/coreos-sulogin-force-generator
mkdir -p /usr/lib/systemd/system-generators
curl --fail --retry 3 --retry-all-errors -sSLo "${SULOGIN_GENERATOR}" \
    "https://raw.githubusercontent.com/coreos/fedora-coreos-config/refs/heads/stable/overlay.d/05core/usr/lib/systemd/system-generators/coreos-sulogin-force-generator"
chmod +x "${SULOGIN_GENERATOR}"
unset -v SULOGIN_GENERATOR

# -- Sync media stack from negativo17 --
# main pulled less-crippled media/GPU userspace from neg17 at priority 90.
# Bazzite enables neg17 at priority 4 with mesa-* excluded and relies on
# terra-mesa, so only the non-mesa overrides are synced here. VERIFY the
# media/GPU stack behaves correctly without these before finalizing.
echo "==> Distro-syncing media stack overrides from negativo17..."
declare -a NEG17_OVERRIDES=(
    intel-gmmlib
    intel-mediasdk
    intel-vpl-gpu-rt
    libheif
    libva
    libva-intel-media-driver
)

dnf5 distro-sync \
    --skip-unavailable \
    -y \
    --repo='fedora-multimedia*' \
    "${NEG17_OVERRIDES[@]}"

# -- Add linuxbrew to sudo secure_path --
# main appended /home/linuxbrew/.linuxbrew/bin to sudoers' secure_path.
# VERIFY the ghcr.io/ublue-os/brew image already covers this; if so, this
# section can be dropped.
echo "==> Configuring sudo secure_path for linuxbrew..."
if ! grep -q "linuxbrew" /etc/sudoers; then
    sed -Ei \
        "s|secure_path = (.*)|secure_path = \\1:/home/linuxbrew/.linuxbrew/bin|" \
        /etc/sudoers
fi
