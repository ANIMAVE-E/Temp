#!/usr/bin/env bash
# Setup for DevOps Lab problem: Edit a File and Keep a Backup
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'config'
mkdir -p "$(dirname 'config/service.conf')"
base64 -d > 'config/service.conf' <<'__B64__'
bmFtZT1vcmRlcnMKbG9nX2xldmVsPWluZm8KdGltZW91dD0zMAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'config/service.conf'

# file dates (some tasks depend on them)
chmod 755 'config'

echo "Ready: $H"
