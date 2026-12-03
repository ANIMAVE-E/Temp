#!/usr/bin/env bash
# Setup for DevOps Lab problem: Make Only Shell Scripts Executable
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'tools'
mkdir -p "$(dirname 'tools/notes.txt')"
base64 -d > 'tools/notes.txt' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'tools/rollback.sh')"
base64 -d > 'tools/rollback.sh' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'tools/cleanup.sh')"
base64 -d > 'tools/cleanup.sh' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'tools/migrate.py')"
base64 -d > 'tools/migrate.py' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'tools/deploy.sh')"
base64 -d > 'tools/deploy.sh' <<'__B64__'
eAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'tools/notes.txt'
chmod 644 'tools/rollback.sh'
chmod 644 'tools/cleanup.sh'
chmod 644 'tools/migrate.py'
chmod 644 'tools/deploy.sh'

# file dates (some tasks depend on them)
chmod 755 'tools'

echo "Ready: $H"
