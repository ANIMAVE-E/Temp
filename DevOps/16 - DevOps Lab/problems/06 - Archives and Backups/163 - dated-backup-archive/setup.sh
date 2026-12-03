#!/usr/bin/env bash
# Setup for DevOps Lab problem: Make a Dated Backup Archive
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'app'
mkdir -p 'app/conf'
mkdir -p "$(dirname 'app/main.py')"
base64 -d > 'app/main.py' <<'__B64__'
cHJpbnQoJ2hpJykK
__B64__
mkdir -p "$(dirname 'app/conf/app.yml')"
base64 -d > 'app/conf/app.yml' <<'__B64__'
cG9ydDogODA4MAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'app/main.py'
chmod 644 'app/conf/app.yml'

# file dates (some tasks depend on them)
chmod 755 'app/conf'
chmod 755 'app'

echo "Ready: $H"
