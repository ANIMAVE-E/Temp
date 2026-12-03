#!/usr/bin/env bash
# Setup for DevOps Lab problem: Find Where a Command Lives
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p "$(dirname 'README.txt')"
base64 -d > 'README.txt' <<'__B64__'
V2hpY2ggdGFyIHJ1bnMgd2hlbiB5b3UgdHlwZSB0YXI/Cg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'README.txt'

# file dates (some tasks depend on them)

echo "Ready: $H"
