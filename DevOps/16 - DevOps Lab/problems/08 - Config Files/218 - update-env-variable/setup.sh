#!/usr/bin/env bash
# Setup for DevOps Lab problem: Update an Environment Variable
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'app'
mkdir -p "$(dirname 'app/.env')"
base64 -d > 'app/.env' <<'__B64__'
QVBQX0VOVj1wcm9kdWN0aW9uCkxPR19MRVZFTD1pbmZvCkRCX0hPU1Q9ZGIuaW50ZXJuYWwK
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'app/.env'

# file dates (some tasks depend on them)
chmod 755 'app'

echo "Ready: $H"
