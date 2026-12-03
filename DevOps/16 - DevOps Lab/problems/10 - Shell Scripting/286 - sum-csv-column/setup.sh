#!/usr/bin/env bash
# Setup for DevOps Lab problem: Sum a CSV Column in a Loop
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p "$(dirname 'orders.csv')"
base64 -d > 'orders.csv' <<'__B64__'
MSxib29rLDI1MAoyLHBlbiw0MAozLGJhZywxMjAwCjQsbXVnLDE4MAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'orders.csv'

# file dates (some tasks depend on them)

echo "Ready: $H"
