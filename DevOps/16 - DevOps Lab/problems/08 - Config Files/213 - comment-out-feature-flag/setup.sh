#!/usr/bin/env bash
# Setup for DevOps Lab problem: Disable a Feature Flag
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'config'
mkdir -p "$(dirname 'config/flags.conf')"
base64 -d > 'config/flags.conf' <<'__B64__'
IyBmZWF0dXJlIGZsYWdzCmVuYWJsZV9zZWFyY2g9dHJ1ZQplbmFibGVfYmV0YT10cnVlCmVuYWJs
ZV9kYXJrX21vZGU9ZmFsc2UK
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'config/flags.conf'

# file dates (some tasks depend on them)
chmod 755 'config'

echo "Ready: $H"
