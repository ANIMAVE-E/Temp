#!/usr/bin/env bash
# Setup for DevOps Lab problem: Point current at the Latest Release
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'releases'
mkdir -p 'releases/v1.1.0'
mkdir -p 'releases/v1.2.0'
mkdir -p 'releases/v1.0.0'
mkdir -p "$(dirname 'releases/v1.1.0/VERSION')"
base64 -d > 'releases/v1.1.0/VERSION' <<'__B64__'
dmVyc2lvbiB2MS4xLjAK
__B64__
mkdir -p "$(dirname 'releases/v1.2.0/VERSION')"
base64 -d > 'releases/v1.2.0/VERSION' <<'__B64__'
dmVyc2lvbiB2MS4yLjAK
__B64__
mkdir -p "$(dirname 'releases/v1.0.0/VERSION')"
base64 -d > 'releases/v1.0.0/VERSION' <<'__B64__'
dmVyc2lvbiB2MS4wLjAK
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'releases/v1.1.0/VERSION'
chmod 644 'releases/v1.2.0/VERSION'
chmod 644 'releases/v1.0.0/VERSION'

# file dates (some tasks depend on them)
chmod 755 'releases/v1.0.0'
chmod 755 'releases/v1.2.0'
chmod 755 'releases/v1.1.0'
chmod 755 'releases'

echo "Ready: $H"
