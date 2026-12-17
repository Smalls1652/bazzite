#!/usr/bin/env bash
#
# Remove packages that would remain on the Fedora atomic desktop preview
# base images once ublue-os/main is dropped.
#
# Mirrors the package exclusions and removals from ublue-os/main that are
# not already handled elsewhere in the Bazzite build:
#   - gnome-software-rpm-ostree: covered by configure-gnome.sh removing
#     gnome-software entirely, so it is not repeated here.
#
# Requires: BASE_IMAGE_NAME set to 'silverblue' (GNOME) or 'kinoite' (KDE).
#
set -xeuo pipefail

echo "::group::Remove main-parity packages"
trap 'echo "::endgroup::"' EXIT

# -- Define packages to remove --
# Removed on all Bazzite variants.
declare -a REMOVE_ALL=(
    fedora-flathub-remote    # Flathub remote is configured via flatpakrepo file + unit
    fedora-third-party       # Fedora third-party firmware tooling, unwanted on Bazzite
)

# Packages to remove on GNOME (silverblue).
declare -a REMOVE_GNOME=(
    totem-video-thumbnailer
)

# Packages to remove on KDE (kinoite).
declare -a REMOVE_KDE=()

# -- Build the removal list based on the base image --
echo "==> Building removal list for '${BASE_IMAGE_NAME}'..."

if [[ "${BASE_IMAGE_NAME}" == "kinoite" ]]; then
    REMOVE_PACKAGES=( "${REMOVE_KDE[@]}" "${REMOVE_ALL[@]}" )
elif [[ "${BASE_IMAGE_NAME}" == "silverblue" ]]; then
    REMOVE_PACKAGES=( "${REMOVE_GNOME[@]}" "${REMOVE_ALL[@]}" )
else
    echo "ERROR: unknown BASE_IMAGE_NAME '${BASE_IMAGE_NAME}'..." >&2
    exit 1
fi

# -- Remove the packages --
# --skip-unavailable keeps the build working if a package is already gone.
echo "==> Removing packages with dnf5..."
dnf5 -y remove --skip-unavailable "${REMOVE_PACKAGES[@]}"
