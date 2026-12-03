#!/usr/bin/env bash
# Setup for DevOps Lab problem: Convert an INI File to Environment Variables
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'config'
mkdir -p "$(dirname 'config/app.ini')"
base64 -d > 'config/app.ini' <<'__B64__'
W2RhdGFiYXNlXQpob3N0PWRiLmludGVybmFsCnBvcnQ9NTQzMgoKW2NhY2hlXQp1cmw9cmVkaXM6
Ly9jYWNoZTo2Mzc5CnR0bD0zMDAK
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'config/app.ini'

# file dates (some tasks depend on them)
chmod 755 'config'

echo "Ready: $H"
