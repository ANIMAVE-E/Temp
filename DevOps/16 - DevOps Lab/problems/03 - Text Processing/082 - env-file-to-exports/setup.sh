#!/usr/bin/env bash
# Setup for DevOps Lab problem: Turn an .env File into Export Lines
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'config'
mkdir -p "$(dirname 'config/app.env')"
base64 -d > 'config/app.env' <<'__B64__'
IyBkYXRhYmFzZQpEQl9IT1NUPWRiLmludGVybmFsCkRCX1BPUlQ9NTQzMgoKIyBhcHAKQVBQX0VO
Vj1wcm9kdWN0aW9uCgpMT0dfTEVWRUw9aW5mbwo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'config/app.env'

# file dates (some tasks depend on them)
chmod 755 'config'

echo "Ready: $H"
