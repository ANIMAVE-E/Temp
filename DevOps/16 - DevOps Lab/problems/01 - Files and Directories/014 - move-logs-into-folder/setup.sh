#!/usr/bin/env bash
# Setup for DevOps Lab problem: Tidy Log Files into a Folder
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'app'
mkdir -p 'app/vendor'
mkdir -p "$(dirname 'app/util.py')"
base64 -d > 'app/util.py' <<'__B64__'
Y29kZQo=
__B64__
mkdir -p "$(dirname 'app/main.py')"
base64 -d > 'app/main.py' <<'__B64__'
Y29kZQo=
__B64__
mkdir -p "$(dirname 'app/error.log')"
base64 -d > 'app/error.log' <<'__B64__'
bGluZQo=
__B64__
mkdir -p "$(dirname 'app/vendor/install.log')"
base64 -d > 'app/vendor/install.log' <<'__B64__'
dmVuZG9yCg==
__B64__
mkdir -p "$(dirname 'app/access.log')"
base64 -d > 'app/access.log' <<'__B64__'
bGluZQo=
__B64__
mkdir -p "$(dirname 'app/app.log')"
base64 -d > 'app/app.log' <<'__B64__'
bGluZQo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'app/util.py'
chmod 644 'app/main.py'
chmod 644 'app/error.log'
chmod 644 'app/vendor/install.log'
chmod 644 'app/access.log'
chmod 644 'app/app.log'

# file dates (some tasks depend on them)
chmod 755 'app/vendor'
chmod 755 'app'

echo "Ready: $H"
