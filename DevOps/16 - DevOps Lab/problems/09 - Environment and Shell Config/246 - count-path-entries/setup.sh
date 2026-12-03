#!/usr/bin/env bash
# Setup for DevOps Lab problem: Count the Directories in a PATH
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p "$(dirname 'path.txt')"
base64 -d > 'path.txt' <<'__B64__'
L3Vzci9sb2NhbC9zYmluOi91c3IvbG9jYWwvYmluOi91c3Ivc2JpbjovdXNyL2Jpbjovc2Jpbjov
YmluOi9vcHQvdG9vbHMvYmluCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'path.txt'

# file dates (some tasks depend on them)

echo "Ready: $H"
