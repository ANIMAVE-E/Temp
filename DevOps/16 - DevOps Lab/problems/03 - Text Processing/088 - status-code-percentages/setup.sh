#!/usr/bin/env bash
# Setup for DevOps Lab problem: Status Code Percentages
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'data'
mkdir -p "$(dirname 'data/status.txt')"
base64 -d > 'data/status.txt' <<'__B64__'
MjAwCjUwMAo0MDQKMjAwCjIwMAoyMDAKMzAxCjQwNAoyMDAKMjAwCjIwMAoyMDAKNTAwCjQwNAoy
MDAKMjAwCjIwMAoyMDAKNTAwCjQwNAoyMDAKMjAwCjIwMAozMDEKNDA0CjIwMAoyMDAKMjAwCjIw
MAo1MDAKNDA0CjIwMAoyMDAKMjAwCjIwMAo1MDAKNDA0CjIwMAoyMDAKMjAwCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'data/status.txt'

# file dates (some tasks depend on them)
chmod 755 'data'

echo "Ready: $H"
