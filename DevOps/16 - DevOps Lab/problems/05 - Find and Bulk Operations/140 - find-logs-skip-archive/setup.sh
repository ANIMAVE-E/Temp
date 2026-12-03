#!/usr/bin/env bash
# Setup for DevOps Lab problem: Find Logs but Skip the Archive
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'var'
mkdir -p 'var/web'
mkdir -p 'var/app'
mkdir -p 'var/archive'
mkdir -p 'var/archive/2025'
mkdir -p "$(dirname 'var/web/access.log')"
: > 'var/web/access.log'
mkdir -p "$(dirname 'var/archive/old.log')"
: > 'var/archive/old.log'
mkdir -p "$(dirname 'var/archive/2025/app.log')"
: > 'var/archive/2025/app.log'
mkdir -p "$(dirname 'var/app/notes.txt')"
: > 'var/app/notes.txt'
mkdir -p "$(dirname 'var/app/app.log')"
: > 'var/app/app.log'

# permissions (files first, then folders from deepest up)
chmod 644 'var/web/access.log'
chmod 644 'var/archive/old.log'
chmod 644 'var/archive/2025/app.log'
chmod 644 'var/app/notes.txt'
chmod 644 'var/app/app.log'

# file dates (some tasks depend on them)
chmod 755 'var/archive/2025'
chmod 755 'var/archive'
chmod 755 'var/app'
chmod 755 'var/web'
chmod 755 'var'

echo "Ready: $H"
