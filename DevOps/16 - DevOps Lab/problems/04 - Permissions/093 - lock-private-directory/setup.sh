#!/usr/bin/env bash
# Setup for DevOps Lab problem: Lock Down a Private Directory
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'private'
mkdir -p "$(dirname 'private/notes.txt')"
base64 -d > 'private/notes.txt' <<'__B64__'
c2FsYXJ5IG5lZ290aWF0aW9uIG5vdGVzCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'private/notes.txt'

# file dates (some tasks depend on them)
chmod 755 'private'

echo "Ready: $H"
