#!/usr/bin/env bash
# Setup for DevOps Lab problem: Restore a Renamed Config
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'app'
mkdir -p "$(dirname 'app/config.yml.old')"
base64 -d > 'app/config.yml.old' <<'__B64__'
cG9ydDogODA4MApsb2dfbGV2ZWw6IGluZm8Kd29ya2VyczogNAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'app/config.yml.old'

# file dates (some tasks depend on them)
chmod 755 'app'

echo "Ready: $H"
