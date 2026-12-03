#!/usr/bin/env bash
# Setup for DevOps Lab problem: Rename Files with Sequence Numbers
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'scans'
mkdir -p "$(dirname 'scans/b07.png')"
base64 -d > 'scans/b07.png' <<'__B64__'
YjA3LnBuZwo=
__B64__
mkdir -p "$(dirname 'scans/a91.png')"
base64 -d > 'scans/a91.png' <<'__B64__'
YTkxLnBuZwo=
__B64__
mkdir -p "$(dirname 'scans/d12.png')"
base64 -d > 'scans/d12.png' <<'__B64__'
ZDEyLnBuZwo=
__B64__
mkdir -p "$(dirname 'scans/c55.png')"
base64 -d > 'scans/c55.png' <<'__B64__'
YzU1LnBuZwo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'scans/b07.png'
chmod 644 'scans/a91.png'
chmod 644 'scans/d12.png'
chmod 644 'scans/c55.png'

# file dates (some tasks depend on them)
chmod 755 'scans'

echo "Ready: $H"
