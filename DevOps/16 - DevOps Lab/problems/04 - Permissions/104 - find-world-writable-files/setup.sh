#!/usr/bin/env bash
# Setup for DevOps Lab problem: Find World-Writable Files
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'app'
mkdir -p 'app/bin'
mkdir -p 'app/config'
mkdir -p 'app/public'
mkdir -p "$(dirname 'app/bin/run')"
base64 -d > 'app/bin/run' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'app/README.md')"
base64 -d > 'app/README.md' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'app/config/db.yml')"
base64 -d > 'app/config/db.yml' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'app/config/cache.yml')"
base64 -d > 'app/config/cache.yml' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'app/public/index.html')"
base64 -d > 'app/public/index.html' <<'__B64__'
eAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 777 'app/bin/run'
chmod 646 'app/README.md'
chmod 666 'app/config/db.yml'
chmod 644 'app/config/cache.yml'
chmod 664 'app/public/index.html'

# file dates (some tasks depend on them)
chmod 755 'app/public'
chmod 755 'app/config'
chmod 755 'app/bin'
chmod 755 'app'

echo "Ready: $H"
