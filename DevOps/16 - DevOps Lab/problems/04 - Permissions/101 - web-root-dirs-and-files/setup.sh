#!/usr/bin/env bash
# Setup for DevOps Lab problem: Fix Permissions on a Web Root
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'site'
mkdir -p 'site/js'
mkdir -p 'site/css'
mkdir -p 'site/img'
mkdir -p 'site/img/icons'
mkdir -p "$(dirname 'site/index.html')"
base64 -d > 'site/index.html' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'site/css/main.css')"
base64 -d > 'site/css/main.css' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'site/img/icons/cart.svg')"
base64 -d > 'site/img/icons/cart.svg' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'site/img/logo.png')"
base64 -d > 'site/img/logo.png' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'site/js/app.js')"
base64 -d > 'site/js/app.js' <<'__B64__'
eAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 600 'site/index.html'
chmod 640 'site/css/main.css'
chmod 644 'site/img/icons/cart.svg'
chmod 755 'site/img/logo.png'
chmod 777 'site/js/app.js'

# file dates (some tasks depend on them)
chmod 755 'site/img/icons'
chmod 711 'site/img'
chmod 700 'site/css'
chmod 777 'site/js'
chmod 755 'site'

echo "Ready: $H"
