#!/usr/bin/env bash
# Setup for DevOps Lab problem: Make a Tool Runnable by Everyone
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'tools'
mkdir -p "$(dirname 'tools/healthcheck')"
base64 -d > 'tools/healthcheck' <<'__B64__'
IyEvYmluL2Jhc2gKZWNobyBvawo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 700 'tools/healthcheck'

# file dates (some tasks depend on them)
chmod 755 'tools'

echo "Ready: $H"
