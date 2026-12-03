#!/usr/bin/env bash
# Setup for DevOps Lab problem: Sort Photos into Date Folders
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'camera'
mkdir -p "$(dirname 'camera/IMG_20261007_220000.jpg')"
base64 -d > 'camera/IMG_20261007_220000.jpg' <<'__B64__'
SU1HXzIwMjYxMDA3XzIyMDAwMC5qcGcK
__B64__
mkdir -p "$(dirname 'camera/IMG_20261001_090000.jpg')"
base64 -d > 'camera/IMG_20261001_090000.jpg' <<'__B64__'
SU1HXzIwMjYxMDAxXzA5MDAwMC5qcGcK
__B64__
mkdir -p "$(dirname 'camera/IMG_20260912_183000.jpg')"
base64 -d > 'camera/IMG_20260912_183000.jpg' <<'__B64__'
SU1HXzIwMjYwOTEyXzE4MzAwMC5qcGcK
__B64__
mkdir -p "$(dirname 'camera/IMG_20260912_101500.jpg')"
base64 -d > 'camera/IMG_20260912_101500.jpg' <<'__B64__'
SU1HXzIwMjYwOTEyXzEwMTUwMC5qcGcK
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'camera/IMG_20261007_220000.jpg'
chmod 644 'camera/IMG_20261001_090000.jpg'
chmod 644 'camera/IMG_20260912_183000.jpg'
chmod 644 'camera/IMG_20260912_101500.jpg'

# file dates (some tasks depend on them)
chmod 755 'camera'

echo "Ready: $H"
