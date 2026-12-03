#!/usr/bin/env bash
# Setup for DevOps Lab problem: Find Settings That Drifted from Production
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'config'
mkdir -p "$(dirname 'config/local.conf')"
base64 -d > 'config/local.conf' <<'__B64__'
cG9ydD04MDgwCndvcmtlcnM9Mgp0aW1lb3V0PTMwCmNhY2hlPW1lbW9yeQpkZWJ1Zz10cnVlCg==

__B64__
mkdir -p "$(dirname 'config/prod.conf')"
base64 -d > 'config/prod.conf' <<'__B64__'
cG9ydD04MDgwCndvcmtlcnM9OAp0aW1lb3V0PTYwCmNhY2hlPXJlZGlzCnRscz1vbgo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'config/local.conf'
chmod 644 'config/prod.conf'

# file dates (some tasks depend on them)
chmod 755 'config'

echo "Ready: $H"
