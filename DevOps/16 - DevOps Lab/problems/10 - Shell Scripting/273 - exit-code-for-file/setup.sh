#!/usr/bin/env bash
# Setup for DevOps Lab problem: Return the Right Exit Code
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'somedir'
mkdir -p "$(dirname 'README.txt')"
base64 -d > 'README.txt' <<'__B64__'
V3JpdGUgfi9pcy1maWxlLnNoCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'README.txt'

# file dates (some tasks depend on them)
chmod 755 'somedir'

echo "Ready: $H"
