#!/usr/bin/env bash
# Setup for DevOps Lab problem: Remove All Access for Others
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'private-data'
mkdir -p 'private-data/keys'
mkdir -p 'private-data/exports'
mkdir -p 'private-data/exports/2026'
mkdir -p "$(dirname 'private-data/keys/k1')"
base64 -d > 'private-data/keys/k1' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'private-data/summary.txt')"
base64 -d > 'private-data/summary.txt' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'private-data/exports/2026/a.csv')"
base64 -d > 'private-data/exports/2026/a.csv' <<'__B64__'
eAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'private-data/keys/k1'
chmod 644 'private-data/summary.txt'
chmod 644 'private-data/exports/2026/a.csv'

# file dates (some tasks depend on them)
chmod 755 'private-data/exports/2026'
chmod 755 'private-data/exports'
chmod 755 'private-data/keys'
chmod 755 'private-data'

echo "Ready: $H"
