#!/usr/bin/env bash
# Setup for DevOps Lab problem: Generate a JSON Report
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'files'
mkdir -p 'empty'
mkdir -p "$(dirname 'files/c.log')"
: > 'files/c.log'
mkdir -p "$(dirname 'files/a.txt')"
base64 -d > 'files/a.txt' <<'__B64__'
YWJj
__B64__
mkdir -p "$(dirname 'files/b.txt')"
base64 -d > 'files/b.txt' <<'__B64__'
MDEyMzQ1Njc4OQ==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'files/c.log'
chmod 644 'files/a.txt'
chmod 644 'files/b.txt'

# file dates (some tasks depend on them)
chmod 755 'empty'
chmod 755 'files'

echo "Ready: $H"
