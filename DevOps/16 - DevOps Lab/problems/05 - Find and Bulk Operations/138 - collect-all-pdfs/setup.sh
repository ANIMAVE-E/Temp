#!/usr/bin/env bash
# Setup for DevOps Lab problem: Collect Every PDF in One Folder
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'inbox'
mkdir -p 'inbox/2026'
mkdir -p 'inbox/misc'
mkdir -p 'inbox/2026/10'
mkdir -p 'inbox/2026/09'
mkdir -p "$(dirname 'inbox/2026/10/inv-102.pdf')"
base64 -d > 'inbox/2026/10/inv-102.pdf' <<'__B64__'
aW5ib3gvMjAyNi8xMC9pbnYtMTAyLnBkZgo=
__B64__
mkdir -p "$(dirname 'inbox/2026/09/inv-101.pdf')"
base64 -d > 'inbox/2026/09/inv-101.pdf' <<'__B64__'
aW5ib3gvMjAyNi8wOS9pbnYtMTAxLnBkZgo=
__B64__
mkdir -p "$(dirname 'inbox/misc/readme.txt')"
base64 -d > 'inbox/misc/readme.txt' <<'__B64__'
bm90ZQo=
__B64__
mkdir -p "$(dirname 'inbox/misc/inv-103.pdf')"
base64 -d > 'inbox/misc/inv-103.pdf' <<'__B64__'
aW5ib3gvbWlzYy9pbnYtMTAzLnBkZgo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'inbox/2026/10/inv-102.pdf'
chmod 644 'inbox/2026/09/inv-101.pdf'
chmod 644 'inbox/misc/readme.txt'
chmod 644 'inbox/misc/inv-103.pdf'

# file dates (some tasks depend on them)
chmod 755 'inbox/2026/09'
chmod 755 'inbox/2026/10'
chmod 755 'inbox/misc'
chmod 755 'inbox/2026'
chmod 755 'inbox'

echo "Ready: $H"
