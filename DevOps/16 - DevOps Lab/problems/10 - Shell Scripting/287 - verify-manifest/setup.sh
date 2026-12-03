#!/usr/bin/env bash
# Setup for DevOps Lab problem: Check Files Against a Manifest
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'release'
mkdir -p 'release/bin'
mkdir -p "$(dirname 'manifest.txt')"
base64 -d > 'manifest.txt' <<'__B64__'
cmVsZWFzZS9iaW4vYXBwCnJlbGVhc2UvVkVSU0lPTgpyZWxlYXNlL0xJQ0VOU0UKcmVsZWFzZS9i
aW4vaGVscGVyCg==
__B64__
mkdir -p "$(dirname 'release/bin/app')"
: > 'release/bin/app'
mkdir -p "$(dirname 'release/VERSION')"
: > 'release/VERSION'

# permissions (files first, then folders from deepest up)
chmod 644 'manifest.txt'
chmod 644 'release/bin/app'
chmod 644 'release/VERSION'

# file dates (some tasks depend on them)
chmod 755 'release/bin'
chmod 755 'release'

echo "Ready: $H"
