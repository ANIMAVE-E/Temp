#!/usr/bin/env bash
# Setup for DevOps Lab problem: Write a loadenv Function
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'app'
mkdir -p "$(dirname 'app/.env')"
base64 -d > 'app/.env' <<'__B64__'
IyBkYXRhYmFzZQpEQl9IT1NUPWRiLmludGVybmFsCkRCX1BPUlQ9NTQzMgo=
__B64__
mkdir -p "$(dirname '.bashrc')"
base64 -d > '.bashrc' <<'__B64__'
IyB+Ly5iYXNocmMKZXhwb3J0IExBTkc9Qy5VVEYtOAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'app/.env'
chmod 644 '.bashrc'

# file dates (some tasks depend on them)
chmod 755 'app'

echo "Ready: $H"
