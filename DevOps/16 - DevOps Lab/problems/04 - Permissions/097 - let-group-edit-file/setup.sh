#!/usr/bin/env bash
# Setup for DevOps Lab problem: Let the Group Edit a File
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'shared'
mkdir -p "$(dirname 'shared/notes.md')"
base64 -d > 'shared/notes.md' <<'__B64__'
IyBUZWFtIG5vdGVzCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'shared/notes.md'

# file dates (some tasks depend on them)
chmod 755 'shared'

echo "Ready: $H"
