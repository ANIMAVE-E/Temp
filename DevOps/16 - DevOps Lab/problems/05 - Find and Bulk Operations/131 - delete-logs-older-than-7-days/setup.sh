#!/usr/bin/env bash
# Setup for DevOps Lab problem: Delete Logs Older Than 7 Days
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'logs'
mkdir -p "$(dirname 'logs/app-1005.log')"
: > 'logs/app-1005.log'
mkdir -p "$(dirname 'logs/notes.txt')"
: > 'logs/notes.txt'
mkdir -p "$(dirname 'logs/app-1007.log')"
: > 'logs/app-1007.log'
mkdir -p "$(dirname 'logs/app-0927.log')"
: > 'logs/app-0927.log'
mkdir -p "$(dirname 'logs/app-0907.log')"
: > 'logs/app-0907.log'

# permissions (files first, then folders from deepest up)
chmod 644 'logs/app-1005.log'
chmod 644 'logs/notes.txt'
chmod 644 'logs/app-1007.log'
chmod 644 'logs/app-0927.log'
chmod 644 'logs/app-0907.log'

# file dates (some tasks depend on them)
touch -h -d @$((NOW - 172800)) 'logs/app-1005.log'
touch -h -d @$((NOW - 2592000)) 'logs/notes.txt'
touch -h -d @$((NOW - 864000)) 'logs/app-0927.log'
touch -h -d @$((NOW - 2592000)) 'logs/app-0907.log'
chmod 755 'logs'

echo "Ready: $H"
