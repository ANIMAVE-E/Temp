#!/usr/bin/env bash
# Setup for DevOps Lab problem: Convert CSV to JSON Lines
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'data'
mkdir -p "$(dirname 'data/users.csv')"
base64 -d > 'data/users.csv' <<'__B64__'
aWQsbmFtZSxyb2xlCjEsQXNoYSxhZG1pbgoyLEJpbGFsLHZpZXdlcgozLENoYXJ1LGVkaXRvcgo=

__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'data/users.csv'

# file dates (some tasks depend on them)
chmod 755 'data'

echo "Ready: $H"
