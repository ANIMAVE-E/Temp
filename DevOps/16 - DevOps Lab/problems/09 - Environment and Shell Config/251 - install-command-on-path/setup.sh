#!/usr/bin/env bash
# Setup for DevOps Lab problem: Install a Command into Your PATH
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'tools'
mkdir -p "$(dirname 'tools/greet.sh')"
base64 -d > 'tools/greet.sh' <<'__B64__'
IyEvYmluL2Jhc2gKZWNobyBIZWxsbwo=
__B64__
mkdir -p "$(dirname '.bashrc')"
base64 -d > '.bashrc' <<'__B64__'
IyB+Ly5iYXNocmMKZXhwb3J0IExBTkc9Qy5VVEYtOAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'tools/greet.sh'
chmod 644 '.bashrc'

# file dates (some tasks depend on them)
chmod 755 'tools'

echo "Ready: $H"
