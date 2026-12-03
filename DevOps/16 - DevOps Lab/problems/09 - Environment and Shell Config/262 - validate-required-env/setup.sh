#!/usr/bin/env bash
# Setup for DevOps Lab problem: Validate Required Environment Variables
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'bin'

# permissions (files first, then folders from deepest up)

# file dates (some tasks depend on them)
chmod 755 'bin'

echo "Ready: $H"
