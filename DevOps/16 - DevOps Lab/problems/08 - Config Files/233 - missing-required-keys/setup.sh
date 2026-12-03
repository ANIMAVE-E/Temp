#!/usr/bin/env bash
# Setup for DevOps Lab problem: Check a Config for Missing Keys
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p "$(dirname 'required.txt')"
base64 -d > 'required.txt' <<'__B64__'
REJfSE9TVApEQl9QT1JUCkRCX1VTRVIKREJfUEFTU1dPUkQKUkVESVNfVVJMClNFQ1JFVF9LRVkK

__B64__
mkdir -p "$(dirname 'app.env')"
base64 -d > 'app.env' <<'__B64__'
REJfSE9TVD1kYi5pbnRlcm5hbApEQl9VU0VSPWFwcApSRURJU19VUkw9cmVkaXM6Ly9jYWNoZTo2
Mzc5CkxPR19MRVZFTD1pbmZvCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'required.txt'
chmod 644 'app.env'

# file dates (some tasks depend on them)

echo "Ready: $H"
