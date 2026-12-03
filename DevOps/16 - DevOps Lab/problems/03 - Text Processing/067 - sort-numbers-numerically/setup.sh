#!/usr/bin/env bash
# Setup for DevOps Lab problem: Sort Numbers the Right Way
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'data'
mkdir -p "$(dirname 'data/latencies.txt')"
base64 -d > 'data/latencies.txt' <<'__B64__'
MTIwCjkKMTUwMAo0NQoxMAozMDAKODgK
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'data/latencies.txt'

# file dates (some tasks depend on them)
chmod 755 'data'

echo "Ready: $H"
