#!/usr/bin/env bash
# Setup for DevOps Lab problem: Remove Duplicates but Keep the Order
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'data'
mkdir -p "$(dirname 'data/visits.txt')"
base64 -d > 'data/visits.txt' <<'__B64__'
L2hvbWUKL3NlYXJjaAovaG9tZQovcHJvZHVjdC80MgovY2FydAovc2VhcmNoCi9jaGVja291dAov
Y2FydAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'data/visits.txt'

# file dates (some tasks depend on them)
chmod 755 'data'

echo "Ready: $H"
