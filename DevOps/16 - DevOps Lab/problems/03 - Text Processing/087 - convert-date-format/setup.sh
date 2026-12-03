#!/usr/bin/env bash
# Setup for DevOps Lab problem: Convert Dates to ISO Format
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'data'
mkdir -p "$(dirname 'data/events.csv')"
base64 -d > 'data/events.csv' <<'__B64__'
ZXZlbnQsZGF0ZSxvd25lcgpkZXBsb3ksMDcvMTAvMjAyNixhc2hhCmluY2lkZW50LDI4LzA5LzIw
MjYsYmlsYWwKcmV2aWV3LDAxLzExLzIwMjYsY2hhcnUK
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'data/events.csv'

# file dates (some tasks depend on them)
chmod 755 'data'

echo "Ready: $H"
