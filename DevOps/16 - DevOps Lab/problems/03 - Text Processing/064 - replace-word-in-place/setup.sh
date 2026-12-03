#!/usr/bin/env bash
# Setup for DevOps Lab problem: Replace a Word in a File
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'deploy'
mkdir -p "$(dirname 'deploy/env.txt')"
base64 -d > 'deploy/env.txt' <<'__B64__'
RU5WPXN0YWdpbmcKQVBJX1VSTD1odHRwczovL3N0YWdpbmcuYXBpLnNob3AuZXhhbXBsZQpMT0df
QlVDS0VUPWxvZ3Mtc3RhZ2luZwpSRVBMSUNBUz0yCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'deploy/env.txt'

# file dates (some tasks depend on them)
chmod 755 'deploy'

echo "Ready: $H"
