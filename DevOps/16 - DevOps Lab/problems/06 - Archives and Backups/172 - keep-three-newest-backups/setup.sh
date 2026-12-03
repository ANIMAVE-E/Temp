#!/usr/bin/env bash
# Setup for DevOps Lab problem: Keep Only the 3 Newest Backups
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'backups'
mkdir -p "$(dirname 'backups/gamma.tar.gz')"
: > 'backups/gamma.tar.gz'
mkdir -p "$(dirname 'backups/alpha.tar.gz')"
: > 'backups/alpha.tar.gz'
mkdir -p "$(dirname 'backups/beta.tar.gz')"
: > 'backups/beta.tar.gz'
mkdir -p "$(dirname 'backups/zeta.tar.gz')"
: > 'backups/zeta.tar.gz'
mkdir -p "$(dirname 'backups/omega.tar.gz')"
: > 'backups/omega.tar.gz'
mkdir -p "$(dirname 'backups/mid.tar.gz')"
: > 'backups/mid.tar.gz'

# permissions (files first, then folders from deepest up)
chmod 644 'backups/gamma.tar.gz'
chmod 644 'backups/alpha.tar.gz'
chmod 644 'backups/beta.tar.gz'
chmod 644 'backups/zeta.tar.gz'
chmod 644 'backups/omega.tar.gz'
chmod 644 'backups/mid.tar.gz'

# file dates (some tasks depend on them)
touch -h -d @$((NOW - 86400)) 'backups/gamma.tar.gz'
touch -h -d @$((NOW - 432000)) 'backups/alpha.tar.gz'
touch -h -d @$((NOW - 259200)) 'backups/beta.tar.gz'
touch -h -d @$((NOW - 518400)) 'backups/zeta.tar.gz'
touch -h -d @$((NOW - 172800)) 'backups/omega.tar.gz'
touch -h -d @$((NOW - 345600)) 'backups/mid.tar.gz'
chmod 755 'backups'

echo "Ready: $H"
