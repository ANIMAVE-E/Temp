#!/usr/bin/env bash
# Setup for DevOps Lab problem: Give the Group Read-Only Access
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'reports'
mkdir -p "$(dirname 'reports/q3.csv')"
base64 -d > 'reports/q3.csv' <<'__B64__'
cXVhcnRlcixyZXZlbnVlCnEzLDEyMDAwMDAK
__B64__

# permissions (files first, then folders from deepest up)
chmod 600 'reports/q3.csv'

# file dates (some tasks depend on them)
chmod 755 'reports'

echo "Ready: $H"
