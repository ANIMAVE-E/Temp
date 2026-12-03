#!/usr/bin/env bash
# Setup for DevOps Lab problem: Split a Large Archive into Parts
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'backups'
mkdir -p "$(dirname 'backups/data.tar.gz')"
_t=$(mktemp -d); mkdir -p "$_t/d"; head -c 350000 /dev/urandom > "$_t/d/blob"; tar -C "$_t" -czf 'backups/data.tar.gz' d; rm -rf "$_t"

# permissions (files first, then folders from deepest up)
chmod 644 'backups/data.tar.gz'

# file dates (some tasks depend on them)
chmod 755 'backups'

echo "Ready: $H"
