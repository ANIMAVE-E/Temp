#!/usr/bin/env bash
# Setup for DevOps Lab problem: Swap Two CSV Columns
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'data'
mkdir -p "$(dirname 'data/people.csv')"
base64 -d > 'data/people.csv' <<'__B64__'
bmFtZSxlbWFpbApBc2hhLGFzaGFAc2hvcC5leGFtcGxlCkJpbGFsLGJpbGFsQHNob3AuZXhhbXBs
ZQpDaGFydSxjaGFydUBzaG9wLmV4YW1wbGUK
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'data/people.csv'

# file dates (some tasks depend on them)
chmod 755 'data'

echo "Ready: $H"
