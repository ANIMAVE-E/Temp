#!/usr/bin/env bash
# Setup for DevOps Lab problem: Trim Trailing Whitespace
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'src'
mkdir -p "$(dirname 'src/app.py')"
base64 -d > 'src/app.py' <<'__B64__'
ZGVmIG1haW4oKTogICAKICAgIHByaW50KCJoaSIpCQogICAgcmV0dXJuIDAgIAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'src/app.py'

# file dates (some tasks depend on them)
chmod 755 'src'

echo "Ready: $H"
