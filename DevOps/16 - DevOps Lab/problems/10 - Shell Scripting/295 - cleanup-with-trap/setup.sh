#!/usr/bin/env bash
# Setup for DevOps Lab problem: Clean Up with a trap
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p "$(dirname 'work.sh')"
base64 -d > 'work.sh' <<'__B64__'
IyEvYmluL2Jhc2gKdG1wPSQobWt0ZW1wIC1kKQplY2hvICIkdG1wIiA+ICIkSE9NRS9sYXN0LXRt
cC50eHQiCmVjaG8gIndvcmtpbmcgaW4gJHRtcCIKZXhpdCAzCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 755 'work.sh'

# file dates (some tasks depend on them)

echo "Ready: $H"
