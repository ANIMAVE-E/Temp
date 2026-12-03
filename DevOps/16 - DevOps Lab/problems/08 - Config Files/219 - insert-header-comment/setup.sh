#!/usr/bin/env bash
# Setup for DevOps Lab problem: Insert a Header Comment
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'config'
mkdir -p "$(dirname 'config/nginx.conf')"
base64 -d > 'config/nginx.conf' <<'__B64__'
d29ya2VyX3Byb2Nlc3NlcyBhdXRvOwpldmVudHMgeyB3b3JrZXJfY29ubmVjdGlvbnMgMTAyNDsg
fQpodHRwIHsKICAgIGluY2x1ZGUgbWltZS50eXBlczsKfQo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'config/nginx.conf'

# file dates (some tasks depend on them)
chmod 755 'config'

echo "Ready: $H"
