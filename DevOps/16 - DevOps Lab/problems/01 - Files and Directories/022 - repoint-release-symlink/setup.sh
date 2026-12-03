#!/usr/bin/env bash
# Setup for DevOps Lab problem: Switch a Release Symlink
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'releases'
mkdir -p 'releases/v2'
mkdir -p 'releases/v3'
mkdir -p "$(dirname 'releases/v2/VERSION')"
base64 -d > 'releases/v2/VERSION' <<'__B64__'
djIK
__B64__
mkdir -p "$(dirname 'releases/v3/VERSION')"
base64 -d > 'releases/v3/VERSION' <<'__B64__'
djMK
__B64__
mkdir -p "$(dirname 'current')"
ln -sfn 'releases/v2' 'current'

# permissions (files first, then folders from deepest up)
chmod 644 'releases/v2/VERSION'
chmod 644 'releases/v3/VERSION'

# file dates (some tasks depend on them)
chmod 755 'releases/v3'
chmod 755 'releases/v2'
chmod 755 'releases'

echo "Ready: $H"
