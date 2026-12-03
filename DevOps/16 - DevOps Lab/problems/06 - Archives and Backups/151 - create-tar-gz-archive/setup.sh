#!/usr/bin/env bash
# Setup for DevOps Lab problem: Create a Compressed Archive
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'site'
mkdir -p 'site/js'
mkdir -p 'site/css'
mkdir -p "$(dirname 'site/index.html')"
base64 -d > 'site/index.html' <<'__B64__'
PGgxPlNob3A8L2gxPgo=
__B64__
mkdir -p "$(dirname 'site/css/main.css')"
base64 -d > 'site/css/main.css' <<'__B64__'
Ym9keSB7fQo=
__B64__
mkdir -p "$(dirname 'site/js/app.js')"
base64 -d > 'site/js/app.js' <<'__B64__'
aW5pdCgpCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'site/index.html'
chmod 644 'site/css/main.css'
chmod 644 'site/js/app.js'

# file dates (some tasks depend on them)
chmod 755 'site/css'
chmod 755 'site/js'
chmod 755 'site'

echo "Ready: $H"
