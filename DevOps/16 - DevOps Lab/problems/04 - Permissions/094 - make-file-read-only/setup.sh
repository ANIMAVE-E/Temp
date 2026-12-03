#!/usr/bin/env bash
# Setup for DevOps Lab problem: Make a File Read-Only for Everyone
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'etc'
mkdir -p "$(dirname 'etc/release.lock')"
base64 -d > 'etc/release.lock' <<'__B64__'
cmVsZWFzZT00LjIuMAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 664 'etc/release.lock'

# file dates (some tasks depend on them)
chmod 755 'etc'

echo "Ready: $H"
