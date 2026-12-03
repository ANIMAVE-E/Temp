#!/usr/bin/env bash
# Setup for DevOps Lab problem: Back Up a Directory with Hidden Files
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'app'
mkdir -p 'app/.config'
mkdir -p "$(dirname 'app/.config/settings.json')"
base64 -d > 'app/.config/settings.json' <<'__B64__'
eyAiZGVidWciOiBmYWxzZSB9Cg==
__B64__
mkdir -p "$(dirname 'app/routes.js')"
base64 -d > 'app/routes.js' <<'__B64__'
bW9kdWxlLmV4cG9ydHMgPSB7fTsK
__B64__
mkdir -p "$(dirname 'app/.env')"
base64 -d > 'app/.env' <<'__B64__'
REJfUEFTU1dPUkQ9czNjcmV0Cg==
__B64__
mkdir -p "$(dirname 'app/server.js')"
base64 -d > 'app/server.js' <<'__B64__'
cmVxdWlyZSgnLi9yb3V0ZXMnKTsK
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'app/.config/settings.json'
chmod 644 'app/routes.js'
chmod 644 'app/.env'
chmod 644 'app/server.js'

# file dates (some tasks depend on them)
chmod 755 'app/.config'
chmod 755 'app'

echo "Ready: $H"
