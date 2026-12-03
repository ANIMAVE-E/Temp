#!/usr/bin/env bash
# Setup for DevOps Lab problem: Back Up Only Changed Files
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'data'
mkdir -p 'backups'
mkdir -p 'data/users'
mkdir -p 'data/orders'
mkdir -p "$(dirname 'data/orders/3.json')"
: > 'data/orders/3.json'
mkdir -p "$(dirname 'data/orders/2.json')"
: > 'data/orders/2.json'
mkdir -p "$(dirname 'data/orders/1.json')"
: > 'data/orders/1.json'
mkdir -p "$(dirname 'data/users/b.json')"
: > 'data/users/b.json'
mkdir -p "$(dirname 'data/users/a.json')"
: > 'data/users/a.json'
mkdir -p "$(dirname 'backups/.last-run')"
: > 'backups/.last-run'

# permissions (files first, then folders from deepest up)
chmod 644 'data/orders/3.json'
chmod 644 'data/orders/2.json'
chmod 644 'data/orders/1.json'
chmod 644 'data/users/b.json'
chmod 644 'data/users/a.json'
chmod 644 'backups/.last-run'

# file dates (some tasks depend on them)
touch -h -d @$((NOW - 7200)) 'data/orders/3.json'
touch -h -d @$((NOW - 172800)) 'data/orders/2.json'
touch -h -d @$((NOW - 172800)) 'data/orders/1.json'
touch -h -d @$((NOW - 7200)) 'data/users/b.json'
touch -h -d @$((NOW - 172800)) 'data/users/a.json'
touch -h -d @$((NOW - 86400)) 'backups/.last-run'
chmod 755 'data/orders'
chmod 755 'data/users'
chmod 755 'backups'
chmod 755 'data'

echo "Ready: $H"
