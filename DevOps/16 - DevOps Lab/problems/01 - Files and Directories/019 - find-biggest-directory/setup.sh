#!/usr/bin/env bash
# Setup for DevOps Lab problem: Find the Biggest Directory
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'var'
mkdir -p 'var/lib'
mkdir -p 'var/log'
mkdir -p 'var/cache'
mkdir -p "$(dirname 'var/lib/db.dat')"
truncate -s 210000 'var/lib/db.dat'
mkdir -p "$(dirname 'var/log/old.log')"
truncate -s 150000 'var/log/old.log'
mkdir -p "$(dirname 'var/log/app.log')"
truncate -s 150000 'var/log/app.log'
mkdir -p "$(dirname 'var/cache/blob.bin')"
truncate -s 520000 'var/cache/blob.bin'

# permissions (files first, then folders from deepest up)
chmod 644 'var/lib/db.dat'
chmod 644 'var/log/old.log'
chmod 644 'var/log/app.log'
chmod 644 'var/cache/blob.bin'

# file dates (some tasks depend on them)
chmod 755 'var/cache'
chmod 755 'var/log'
chmod 755 'var/lib'
chmod 755 'var'

echo "Ready: $H"
