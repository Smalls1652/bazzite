#!/usr/bin/env bash
#
# Install ublue-os tooling packages.
#
# These packages are normally provided by ublue-os/main layered on top of
# the Fedora atomic desktop preview images. When Bazzite builds directly
# from quay.io/fedora-remix-atomic-desktops-preview/{gnome,kde}, they must
# be installed here or the ujust recipe surface, keyring verification,
# LUKS/FIDO2 tooling, and distrobox configs all break.
#
# Requires: ublue-os/packages and ublue-os/staging coprs already enabled
# (done by bazzite/04-initialize.sh).
#
set -xeuo pipefail

echo "::group::Install ublue-os tooling"
trap 'echo "::endgroup::"' EXIT

# -- Install ublue-os packages --
# ublue-os-just     -> /usr/bin/ujust + base justfile (12-finalize.sh appends imports)
# just              -> the just binary that executes the recipes
# ublue-os-signing  -> uBlue keyrings/certs for signed akmods and RPMs
# ublue-os-luks     -> LUKS/FIDO2 setup support (pairs with pam-u2f packages)
# fedora-repos-archive -> archive repos for EOL packages
# zstd              -> versionlocked by 00-version-lock.sh, used for initramfs
# distrobox         -> binary for the /etc/distrobox/*.ini configs shipped in 12-finalize.sh
echo "==> Installing ublue-os packages..."
dnf5 -y install \
    ublue-os-just \
    ublue-os-signing \
    ublue-os-luks \
    fedora-repos-archive \
    zstd \
    just \
    distrobox

# -- Install cosign from GitHub releases --
# Mirrors main/build_files/github-release-install.sh sigstore/cosign: pick the
# newest x86_64 RPM asset from the latest release and install it directly.
echo "==> Installing cosign from GitHub releases..."

COSIGN_ARCH="${ARCH:-x86_64}"
COSIGN_RELEASE=$(/ctx/tools/ghcurl \
    "https://api.github.com/repos/sigstore/cosign/releases/latest")
COSIGN_RPM_URL=$(jq -r \
    --arg arch "${COSIGN_ARCH}" \
    '.assets
        | sort_by(.created_at)
        | reverse
        | .[]
        | select(.name | test($arch))
        | select(.name | test("rpm$"))
        | .browser_download_url' \
    <<< "${COSIGN_RELEASE}")

if [[ -z "${COSIGN_RPM_URL}" || "${COSIGN_RPM_URL}" == "null" ]]; then
    echo "ERROR: no cosign RPM asset found for '${COSIGN_ARCH}'..." >&2
    exit 1
fi

dnf5 -y install "${COSIGN_RPM_URL}"
unset -v COSIGN_ARCH COSIGN_RELEASE COSIGN_RPM_URL
