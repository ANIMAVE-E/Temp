#!/usr/bin/env bash
# Setup for DevOps Lab problem: Alert When a Directory Is Too Big
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'big'
mkdir -p 'small'
mkdir -p "$(dirname 'small/a')"
base64 -d > 'small/a' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'big/blob')"
truncate -s 300000 'big/blob'

# permissions (files first, then folders from deepest up)
chmod 644 'small/a'
chmod 644 'big/blob'

# file dates (some tasks depend on them)
chmod 755 'small'
chmod 755 'big'

echo "Ready: $H"
