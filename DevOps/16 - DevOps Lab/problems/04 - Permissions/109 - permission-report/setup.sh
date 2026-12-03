#!/usr/bin/env bash
# Setup for DevOps Lab problem: Write a Permission Report
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'bin'
mkdir -p "$(dirname 'bin/notes.md')"
base64 -d > 'bin/notes.md' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'bin/backup.sh')"
base64 -d > 'bin/backup.sh' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'bin/cleanup.sh')"
base64 -d > 'bin/cleanup.sh' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'bin/deploy.sh')"
base64 -d > 'bin/deploy.sh' <<'__B64__'
eAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'bin/notes.md'
chmod 755 'bin/backup.sh'
chmod 700 'bin/cleanup.sh'
chmod 750 'bin/deploy.sh'

# file dates (some tasks depend on them)
chmod 755 'bin'

echo "Ready: $H"
