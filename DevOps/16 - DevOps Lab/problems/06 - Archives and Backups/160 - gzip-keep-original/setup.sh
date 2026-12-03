#!/usr/bin/env bash
# Setup for DevOps Lab problem: Make a gzip Copy and Keep the Original
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p "$(dirname 'config.yml')"
base64 -d > 'config.yml' <<'__B64__'
cG9ydDogODA4MAp3b3JrZXJzOiA0Cg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'config.yml'

# file dates (some tasks depend on them)

echo "Ready: $H"
