#!/usr/bin/env bash
# Setup for DevOps Lab problem: Remove Execute from a Data File
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'data'
mkdir -p "$(dirname 'data/report.csv')"
base64 -d > 'data/report.csv' <<'__B64__'
aWQsdG90YWwKMSw0MAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 755 'data/report.csv'

# file dates (some tasks depend on them)
chmod 755 'data'

echo "Ready: $H"
