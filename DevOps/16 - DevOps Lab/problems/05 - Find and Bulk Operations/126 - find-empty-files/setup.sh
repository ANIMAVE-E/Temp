#!/usr/bin/env bash
# Setup for DevOps Lab problem: Find Empty Files
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'logs'
mkdir -p 'logs/web'
mkdir -p 'logs/app'
mkdir -p "$(dirname 'logs/web/rotated-2.log')"
: > 'logs/web/rotated-2.log'
mkdir -p "$(dirname 'logs/web/today.log')"
base64 -d > 'logs/web/today.log' <<'__B64__'
ZGF0YQo=
__B64__
mkdir -p "$(dirname 'logs/web/rotated-1.log')"
: > 'logs/web/rotated-1.log'
mkdir -p "$(dirname 'logs/app/today.log')"
base64 -d > 'logs/app/today.log' <<'__B64__'
ZGF0YQo=
__B64__
mkdir -p "$(dirname 'logs/app/rotated-1.log')"
: > 'logs/app/rotated-1.log'

# permissions (files first, then folders from deepest up)
chmod 644 'logs/web/rotated-2.log'
chmod 644 'logs/web/today.log'
chmod 644 'logs/web/rotated-1.log'
chmod 644 'logs/app/today.log'
chmod 644 'logs/app/rotated-1.log'

# file dates (some tasks depend on them)
chmod 755 'logs/app'
chmod 755 'logs/web'
chmod 755 'logs'

echo "Ready: $H"
