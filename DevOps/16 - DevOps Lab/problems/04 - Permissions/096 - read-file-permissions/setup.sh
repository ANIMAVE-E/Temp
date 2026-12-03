#!/usr/bin/env bash
# Setup for DevOps Lab problem: Read a File's Permissions
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'bin'
mkdir -p "$(dirname 'bin/backup.sh')"
base64 -d > 'bin/backup.sh' <<'__B64__'
IyEvYmluL2Jhc2gKdGFyIGN6ZiAvdG1wL2JhY2t1cC50Z3ogfi9kYXRhCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 750 'bin/backup.sh'

# file dates (some tasks depend on them)
chmod 755 'bin'

echo "Ready: $H"
