#!/usr/bin/env bash
# Setup for DevOps Lab problem: Create an Uncompressed tar Archive
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'logs'
mkdir -p "$(dirname 'logs/web.log')"
base64 -d > 'logs/web.log' <<'__B64__'
bGluZQo=
__B64__
mkdir -p "$(dirname 'logs/app.log')"
base64 -d > 'logs/app.log' <<'__B64__'
bGluZQo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'logs/web.log'
chmod 644 'logs/app.log'

# file dates (some tasks depend on them)
chmod 755 'logs'

echo "Ready: $H"
