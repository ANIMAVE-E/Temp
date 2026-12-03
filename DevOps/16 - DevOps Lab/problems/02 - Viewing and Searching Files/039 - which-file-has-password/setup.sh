#!/usr/bin/env bash
# Setup for DevOps Lab problem: Which Config Has a Password?
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'configs'
mkdir -p "$(dirname 'configs/db.conf')"
base64 -d > 'configs/db.conf' <<'__B64__'
aG9zdD1kYi5pbnRlcm5hbAp1c2VyPWFwcApwYXNzd29yZD1odW50ZXIyCg==
__B64__
mkdir -p "$(dirname 'configs/app.conf')"
base64 -d > 'configs/app.conf' <<'__B64__'
cG9ydD04MDgwCndvcmtlcnM9NAo=
__B64__
mkdir -p "$(dirname 'configs/cache.conf')"
base64 -d > 'configs/cache.conf' <<'__B64__'
aG9zdD1yZWRpcy5pbnRlcm5hbAp0dGw9MzAwCg==
__B64__
mkdir -p "$(dirname 'configs/queue.conf')"
base64 -d > 'configs/queue.conf' <<'__B64__'
YnJva2VyPXJhYmJpdC5pbnRlcm5hbApwcmVmZXRjaD0yMAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'configs/db.conf'
chmod 644 'configs/app.conf'
chmod 644 'configs/cache.conf'
chmod 644 'configs/queue.conf'

# file dates (some tasks depend on them)
chmod 755 'configs'

echo "Ready: $H"
