#!/usr/bin/env bash
# Setup for DevOps Lab problem: Sort Files into Folders by Extension
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'inbox'
mkdir -p "$(dirname 'inbox/b.log')"
base64 -d > 'inbox/b.log' <<'__B64__'
Yi5sb2cK
__B64__
mkdir -p "$(dirname 'inbox/e.json')"
base64 -d > 'inbox/e.json' <<'__B64__'
ZS5qc29uCg==
__B64__
mkdir -p "$(dirname 'inbox/notes')"
base64 -d > 'inbox/notes' <<'__B64__'
bm90ZXMK
__B64__
mkdir -p "$(dirname 'inbox/LICENSE')"
base64 -d > 'inbox/LICENSE' <<'__B64__'
TElDRU5TRQo=
__B64__
mkdir -p "$(dirname 'inbox/d.csv')"
base64 -d > 'inbox/d.csv' <<'__B64__'
ZC5jc3YK
__B64__
mkdir -p "$(dirname 'inbox/c.csv')"
base64 -d > 'inbox/c.csv' <<'__B64__'
Yy5jc3YK
__B64__
mkdir -p "$(dirname 'inbox/a.log')"
base64 -d > 'inbox/a.log' <<'__B64__'
YS5sb2cK
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'inbox/b.log'
chmod 644 'inbox/e.json'
chmod 644 'inbox/notes'
chmod 644 'inbox/LICENSE'
chmod 644 'inbox/d.csv'
chmod 644 'inbox/c.csv'
chmod 644 'inbox/a.log'

# file dates (some tasks depend on them)
chmod 755 'inbox'

echo "Ready: $H"
