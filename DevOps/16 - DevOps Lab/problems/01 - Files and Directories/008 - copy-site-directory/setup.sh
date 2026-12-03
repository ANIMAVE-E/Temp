#!/usr/bin/env bash
# Setup for DevOps Lab problem: Copy a Whole Directory
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'site'
mkdir -p 'site/about'
mkdir -p 'site/assets'
mkdir -p 'site/assets/js'
mkdir -p 'site/assets/css'
mkdir -p "$(dirname 'site/about/index.html')"
base64 -d > 'site/about/index.html' <<'__B64__'
PGgxPkFib3V0PC9oMT4K
__B64__
mkdir -p "$(dirname 'site/assets/css/style.css')"
base64 -d > 'site/assets/css/style.css' <<'__B64__'
Ym9keSB7IG1hcmdpbjogMDsgfQo=
__B64__
mkdir -p "$(dirname 'site/assets/js/app.js')"
base64 -d > 'site/assets/js/app.js' <<'__B64__'
Y29uc29sZS5sb2coJ3JlYWR5Jyk7Cg==
__B64__
mkdir -p "$(dirname 'site/index.html')"
base64 -d > 'site/index.html' <<'__B64__'
PGgxPkhvbWU8L2gxPgo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'site/about/index.html'
chmod 644 'site/assets/css/style.css'
chmod 644 'site/assets/js/app.js'
chmod 644 'site/index.html'

# file dates (some tasks depend on them)
chmod 755 'site/assets/css'
chmod 755 'site/assets/js'
chmod 755 'site/assets'
chmod 755 'site/about'
chmod 755 'site'

echo "Ready: $H"
