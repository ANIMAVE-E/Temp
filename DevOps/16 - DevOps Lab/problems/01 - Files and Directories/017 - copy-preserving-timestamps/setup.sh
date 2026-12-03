#!/usr/bin/env bash
# Setup for DevOps Lab problem: Copy a File and Keep Its Timestamp
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'data'
mkdir -p "$(dirname 'data/export.csv')"
base64 -d > 'data/export.csv' <<'__B64__'
aWQsYW1vdW50CjEsNDAKMiw2MAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'data/export.csv'

# file dates (some tasks depend on them)
touch -h -d @1774980000 'data/export.csv'
chmod 755 'data'

echo "Ready: $H"
