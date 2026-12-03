#!/usr/bin/env bash
# Setup for DevOps Lab problem: Delete Blank Lines
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'notes'
mkdir -p "$(dirname 'notes/standup.txt')"
base64 -d > 'notes/standup.txt' <<'__B64__'
QXNoYTogc2hpcHBlZCBsb2dpbiBmaXgKCgpCaWxhbDogcmV2aWV3aW5nIGNhcnQgUFIKCkNoYXJ1
OiBvbiBjYWxsCgo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'notes/standup.txt'

# file dates (some tasks depend on them)
chmod 755 'notes'

echo "Ready: $H"
