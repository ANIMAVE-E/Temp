#!/usr/bin/env bash
# Setup for DevOps Lab problem: Create a Project Skeleton
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p "$(dirname 'notes.txt')"
base64 -d > 'notes.txt' <<'__B64__'
VGhlIG5ldyBzZXJ2aWNlIGxpdmVzIGluIH4vd2ViYXBwCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'notes.txt'

# file dates (some tasks depend on them)

echo "Ready: $H"
