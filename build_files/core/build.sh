#!/usr/bin/env bash
#
# Orchestration script for the core build steps that replace the layers
# ublue-os/main used to provide on top of the Fedora atomic desktop
# preview images.
#
set -xeuo pipefail

echo "--- Starting core build ---"

/ctx/core/00-install-ublue-tooling.sh
/ctx/core/01-install-system-files.sh
/ctx/core/02-install-packages.sh
/ctx/core/03-remove-packages.sh
/ctx/core/04-apply-behaviors.sh

echo "--- Core build complete ---"
