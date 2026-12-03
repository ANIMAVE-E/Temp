#!/usr/bin/env bash
# Setup for DevOps Lab problem: Fix SSH Key Permissions
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p '.ssh'
mkdir -p "$(dirname '.ssh/id_ed25519.pub')"
base64 -d > '.ssh/id_ed25519.pub' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname '.ssh/id_ed25519')"
base64 -d > '.ssh/id_ed25519' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname '.ssh/authorized_keys')"
base64 -d > '.ssh/authorized_keys' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname '.ssh/config')"
base64 -d > '.ssh/config' <<'__B64__'
eAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 '.ssh/id_ed25519.pub'
chmod 644 '.ssh/id_ed25519'
chmod 666 '.ssh/authorized_keys'
chmod 664 '.ssh/config'

# file dates (some tasks depend on them)
chmod 755 '.ssh'

echo "Ready: $H"
