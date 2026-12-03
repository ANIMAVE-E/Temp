#!/usr/bin/env bash
# Setup for DevOps Lab problem: Join Lines with Commas
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'data'
mkdir -p "$(dirname 'data/hosts.txt')"
base64 -d > 'data/hosts.txt' <<'__B64__'
d2ViLTEKd2ViLTIKd2ViLTMKd29ya2VyLTEKd29ya2VyLTIK
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'data/hosts.txt'

# file dates (some tasks depend on them)
chmod 755 'data'

echo "Ready: $H"
