#!/usr/bin/env bash
# Setup for DevOps Lab problem: Add a Missing Setting
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'config'
mkdir -p "$(dirname 'config/db.conf')"
base64 -d > 'config/db.conf' <<'__B64__'
aG9zdD1kYi5pbnRlcm5hbApwb3J0PTU0MzIKcG9vbD0yMAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'config/db.conf'

# file dates (some tasks depend on them)
chmod 755 'config'

echo "Ready: $H"
