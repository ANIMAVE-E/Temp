#!/usr/bin/env bash
# Setup for DevOps Lab problem: Find the Variables a Script Adds
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p "$(dirname 'setup-env.sh')"
base64 -d > 'setup-env.sh' <<'__B64__'
ZXhwb3J0IEtVQkVDT05GSUc9JEhPTUUvLmt1YmUvY29uZmlnCmV4cG9ydCBBV1NfUkVHSU9OPWFw
LXNvdXRoLTEKZXhwb3J0IEFXU19QUk9GSUxFPXByb2QKTE9DQUxfT05MWT0xCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'setup-env.sh'

# file dates (some tasks depend on them)

echo "Ready: $H"
