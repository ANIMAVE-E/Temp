#!/usr/bin/env bash
# Setup for DevOps Lab problem: Remove Duplicate PATH Entries
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p "$(dirname '.bashrc')"
base64 -d > '.bashrc' <<'__B64__'
IyB+Ly5iYXNocmMKZXhwb3J0IFBBVEg9IiRIT01FL2JpbjovdXNyL2xvY2FsL2JpbjokUEFUSDok
SE9NRS9iaW46L3Vzci9sb2NhbC9iaW4iCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 '.bashrc'

# file dates (some tasks depend on them)

echo "Ready: $H"
