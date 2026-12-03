#!/usr/bin/env bash
# Setup for DevOps Lab problem: Link to a Shared Config File
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'config'
mkdir -p "$(dirname 'config/app.conf')"
base64 -d > 'config/app.conf' <<'__B64__'
ZW52PXByb2R1Y3Rpb24KcG9ydD04MDgwCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'config/app.conf'

# file dates (some tasks depend on them)
chmod 755 'config'

echo "Ready: $H"
