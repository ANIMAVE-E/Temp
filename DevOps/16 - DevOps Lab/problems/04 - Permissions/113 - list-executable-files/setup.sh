#!/usr/bin/env bash
# Setup for DevOps Lab problem: List Every Executable File
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'bin'
mkdir -p 'tools'
mkdir -p 'tools/lib'
mkdir -p "$(dirname 'bin/notes.md')"
base64 -d > 'bin/notes.md' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'bin/backup.sh')"
base64 -d > 'bin/backup.sh' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'tools/run.py')"
base64 -d > 'tools/run.py' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'tools/lib/data.json')"
base64 -d > 'tools/lib/data.json' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'tools/lib/helper.sh')"
base64 -d > 'tools/lib/helper.sh' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'tools/deploy')"
base64 -d > 'tools/deploy' <<'__B64__'
eAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'bin/notes.md'
chmod 755 'bin/backup.sh'
chmod 664 'tools/run.py'
chmod 644 'tools/lib/data.json'
chmod 744 'tools/lib/helper.sh'
chmod 755 'tools/deploy'

# file dates (some tasks depend on them)
chmod 755 'tools/lib'
chmod 755 'tools'
chmod 755 'bin'

echo "Ready: $H"
