#!/usr/bin/env bash
# Setup for DevOps Lab problem: Remove Duplicate Keys and Keep the Last Value
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'etc'
mkdir -p "$(dirname 'etc/app.conf')"
base64 -d > 'etc/app.conf' <<'__B64__'
cG9ydD04MDgwCndvcmtlcnM9NApsb2dfbGV2ZWw9aW5mbwp3b3JrZXJzPTE2CnRpbWVvdXQ9MzAK
cG9ydD05MDkwCmNhY2hlPXJlZGlzCmxvZ19sZXZlbD1kZWJ1Zwo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'etc/app.conf'

# file dates (some tasks depend on them)
chmod 755 'etc'

echo "Ready: $H"
