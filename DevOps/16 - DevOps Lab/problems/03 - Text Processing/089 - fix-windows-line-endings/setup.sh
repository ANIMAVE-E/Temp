#!/usr/bin/env bash
# Setup for DevOps Lab problem: Fix Windows Line Endings
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'scripts'
mkdir -p "$(dirname 'scripts/deploy.sh')"
base64 -d > 'scripts/deploy.sh' <<'__B64__'
IyEvYmluL2Jhc2gNCnNldCAtZQ0KZWNobyBkZXBsb3lpbmcNCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'scripts/deploy.sh'

# file dates (some tasks depend on them)
chmod 755 'scripts'

echo "Ready: $H"
