#!/usr/bin/env bash
# Setup for DevOps Lab problem: Build a Health Report
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'status'
mkdir -p "$(dirname 'status/cache.status')"
base64 -d > 'status/cache.status' <<'__B64__'
ZG93bgo=
__B64__
mkdir -p "$(dirname 'status/api.status')"
base64 -d > 'status/api.status' <<'__B64__'
dXAK
__B64__
mkdir -p "$(dirname 'status/web.status')"
base64 -d > 'status/web.status' <<'__B64__'
dXAK
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'status/cache.status'
chmod 644 'status/api.status'
chmod 644 'status/web.status'

# file dates (some tasks depend on them)
chmod 755 'status'

echo "Ready: $H"
