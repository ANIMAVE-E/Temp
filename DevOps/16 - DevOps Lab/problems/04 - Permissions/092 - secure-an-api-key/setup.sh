#!/usr/bin/env bash
# Setup for DevOps Lab problem: Secure an API Key File
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'secrets'
mkdir -p "$(dirname 'secrets/api.key')"
base64 -d > 'secrets/api.key' <<'__B64__'
c2tfbGl2ZV81MUg4ZXhhbXBsZQo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'secrets/api.key'

# file dates (some tasks depend on them)
chmod 755 'secrets'

echo "Ready: $H"
