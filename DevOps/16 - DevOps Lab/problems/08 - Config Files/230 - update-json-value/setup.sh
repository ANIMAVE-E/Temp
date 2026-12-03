#!/usr/bin/env bash
# Setup for DevOps Lab problem: Update a Value in a JSON Config
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'config'
mkdir -p "$(dirname 'config/app.json')"
base64 -d > 'config/app.json' <<'__B64__'
ewogICJuYW1lIjogIm9yZGVycyIsCiAgInRpbWVvdXQiOiAzMCwKICAicmV0cmllcyI6IDMsCiAg
InJlYWRfdGltZW91dCI6IDMwCn0K
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'config/app.json'

# file dates (some tasks depend on them)
chmod 755 'config'

echo "Ready: $H"
