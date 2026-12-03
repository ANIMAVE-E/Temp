#!/usr/bin/env bash
# Setup for DevOps Lab problem: Prune Old Backups but Keep at Least 3
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'backups'
mkdir -p "$(dirname 'backups/b4.tar.gz')"
: > 'backups/b4.tar.gz'
mkdir -p "$(dirname 'backups/b5.tar.gz')"
: > 'backups/b5.tar.gz'
mkdir -p "$(dirname 'backups/b2.tar.gz')"
: > 'backups/b2.tar.gz'
mkdir -p "$(dirname 'backups/b6.tar.gz')"
: > 'backups/b6.tar.gz'
mkdir -p "$(dirname 'backups/b3.tar.gz')"
: > 'backups/b3.tar.gz'
mkdir -p "$(dirname 'backups/b1.tar.gz')"
: > 'backups/b1.tar.gz'

# permissions (files first, then folders from deepest up)
chmod 644 'backups/b4.tar.gz'
chmod 644 'backups/b5.tar.gz'
chmod 644 'backups/b2.tar.gz'
chmod 644 'backups/b6.tar.gz'
chmod 644 'backups/b3.tar.gz'
chmod 644 'backups/b1.tar.gz'

# file dates (some tasks depend on them)
touch -h -d @$((NOW - 3456000)) 'backups/b4.tar.gz'
touch -h -d @$((NOW - 4320000)) 'backups/b5.tar.gz'
touch -h -d @$((NOW - 1728000)) 'backups/b2.tar.gz'
touch -h -d @$((NOW - 5184000)) 'backups/b6.tar.gz'
touch -h -d @$((NOW - 2592000)) 'backups/b3.tar.gz'
touch -h -d @$((NOW - 86400)) 'backups/b1.tar.gz'
chmod 755 'backups'

echo "Ready: $H"
