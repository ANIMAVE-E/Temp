#!/usr/bin/env bash
# Setup for DevOps Lab problem: Decompress a gzip File
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'data'
mkdir -p "$(dirname 'data/export.csv.gz')"
base64 -d > 'data/export.csv.gz' <<'__B64__'
H4sICJGeEWsAA2V4cG9ydC5jc3YAy0zRKckvSczhMtQxMeAy0jEz4DLWsTTgAgBx+21ZGAAAAA==

__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'data/export.csv.gz'

# file dates (some tasks depend on them)
chmod 755 'data'

echo "Ready: $H"
