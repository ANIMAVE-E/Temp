#!/usr/bin/env bash
# Setup for DevOps Lab problem: Convert Text to Uppercase
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'data'
mkdir -p "$(dirname 'data/regions.txt')"
base64 -d > 'data/regions.txt' <<'__B64__'
YXAtc291dGgtMQp1cy1lYXN0LTEKZXUtd2VzdC0yCmFwLXNvdXRoZWFzdC0xCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'data/regions.txt'

# file dates (some tasks depend on them)
chmod 755 'data'

echo "Ready: $H"
