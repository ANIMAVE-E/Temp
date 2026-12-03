#!/usr/bin/env bash
# Setup for DevOps Lab problem: Save a Directory Listing
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'projects'
mkdir -p 'projects/api'
mkdir -p 'projects/worker'
mkdir -p 'projects/billing'
mkdir -p 'projects/frontend'
mkdir -p "$(dirname 'projects/notes.md')"
base64 -d > 'projects/notes.md' <<'__B64__'
IyBQcm9qZWN0cwo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'projects/notes.md'

# file dates (some tasks depend on them)
chmod 755 'projects/frontend'
chmod 755 'projects/billing'
chmod 755 'projects/worker'
chmod 755 'projects/api'
chmod 755 'projects'

echo "Ready: $H"
