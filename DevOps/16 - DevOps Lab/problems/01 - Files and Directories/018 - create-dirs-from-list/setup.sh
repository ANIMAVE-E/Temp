#!/usr/bin/env bash
# Setup for DevOps Lab problem: Create Service Folders from a List
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p "$(dirname 'services.txt')"
base64 -d > 'services.txt' <<'__B64__'
YXV0aApiaWxsaW5nCmNhdGFsb2cKc2VhcmNoCm5vdGlmaWVyCmdhdGV3YXkK
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'services.txt'

# file dates (some tasks depend on them)

echo "Ready: $H"
