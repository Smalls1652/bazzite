#!/usr/bin/env bash
#
# Install system files normally provided by ublue-os/main sys_files.
#
# These files are expected to exist by bazzite/finalize.sh, which assigns
# chunk attributes to them. When main is dropped, they are written directly
# here so the image keeps zstd initramfs compression, coredump retention,
# and the dnf5 copr chroot-selection fix.
#
set -xeuo pipefail

echo "::group::Install system files"
trap 'echo "::endgroup::"' EXIT

# -- Dracut compression --
# Use zstd for initramfs compression.
echo "==> Writing /usr/lib/dracut/dracut.conf.d/10-compression.conf..."
mkdir -p /usr/lib/dracut/dracut.conf.d
cat > /usr/lib/dracut/dracut.conf.d/10-compression.conf <<'EOF'
compress="zstd"
EOF

# -- Coredump retention --
# Delete coredumps older than 5 days instead of the default 14.
echo "==> Writing /usr/lib/tmpfiles.d/coredump.conf..."
mkdir -p /usr/lib/tmpfiles.d
cat > /usr/lib/tmpfiles.d/coredump.conf <<'EOF'
# Delete coredumps older than 5 days old; instead of 14 days, this should be enough time to debug them
d /var/lib/systemd/coredump 0755 root root 5d
EOF

# -- dnf5 copr chroot selection --
# Override dnf5's default behavior of using the ID from /etc/os-release to
# select the copr chroot (which does not exist for Bazzite), so that
# `dnf5 copr enable` works without explicitly listing chroots.
echo "==> Writing /usr/share/dnf/plugins/copr.vendor.conf..."
mkdir -p /usr/share/dnf/plugins
cat > /usr/share/dnf/plugins/copr.vendor.conf <<'EOF'
# This override is to handle the default behavior of dnf5 using ID at /etc/os-release
# to select which chroot gets used to fetch the copr repo.
#
# An example of the behavior displayed without this override in Bazzite:
# sudo dnf5 copr enable ublue-os/bling
#  https://copr.fedorainfracloud.org/api_3/rpmrepo/ublue-os/bling/bazzite-41/                          100% | 946.0   B/s | 500.0   B |  00m01s
# Chroot not found in the given Copr project (bazzite-41-x86_64).                                      You can choose one of the available chroots explicitly:
#  fedora-38-x86_64
#  fedora-39-x86_64
#  fedora-40-x86_64
#  fedora-41-x86_64
#  fedora-rawhide-x86_64
#
# See:
#   https://github.com/rpm-software-management/dnf5/blob/01d4df824ff4a94ae1fc288f81923d02ba71173a/dnf5-plugins/copr_plugin/copr_config.cpp#L79-L81
#   https://github.com/rpm-software-management/dnf5/blob/01d4df824ff4a94ae1fc288f81923d02ba71173a/dnf5-plugins/copr_plugin/copr_repo.cpp#L146

[main]
distribution = fedora
EOF
