#!/usr/bin/env bash
# Setup for DevOps Lab problem: Read One Value from a Config
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'etc'
mkdir -p "$(dirname 'etc/db.conf')"
base64 -d > 'etc/db.conf' <<'__B64__'
IyBwb3N0Z3JlcyB0dW5pbmcKbGlzdGVuX2FkZHJlc3NlcyA9ICcqJwptYXhfY29ubmVjdGlvbnMg
PSAyNTAKc2hhcmVkX2J1ZmZlcnMgPSAyR0IKI21heF9jb25uZWN0aW9ucyA9IDEwMAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'etc/db.conf'

# file dates (some tasks depend on them)
chmod 755 'etc'

echo "Ready: $H"
