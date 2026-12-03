#!/usr/bin/env bash
# Setup for DevOps Lab problem: Fix a Directory Nobody Can Enter
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'web'
mkdir -p 'web/public'

# permissions (files first, then folders from deepest up)

# file dates (some tasks depend on them)
chmod 644 'web/public'
chmod 755 'web'

echo "Ready: $H"
