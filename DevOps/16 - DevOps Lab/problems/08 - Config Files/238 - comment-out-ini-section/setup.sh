#!/usr/bin/env bash
# Setup for DevOps Lab problem: Disable a Whole Section
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'config'
mkdir -p "$(dirname 'config/app.ini')"
base64 -d > 'config/app.ini' <<'__B64__'
W3NlcnZlcl0KcG9ydD04MDgwCgpbbGVnYWN5XQplbmRwb2ludD1odHRwOi8vb2xkLmludGVybmFs
CnRpbWVvdXQ9OTAKCltjYWNoZV0KdHRsPTMwMAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'config/app.ini'

# file dates (some tasks depend on them)
chmod 755 'config'

echo "Ready: $H"
