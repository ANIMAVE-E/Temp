#!/usr/bin/env bash
# Setup for DevOps Lab problem: Archive Only the Files in a List
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'app'
mkdir -p 'app/logs'
mkdir -p 'app/conf'
mkdir -p "$(dirname 'app/main.py')"
base64 -d > 'app/main.py' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'app/logs/app.log')"
base64 -d > 'app/logs/app.log' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'app/conf/app.yml')"
base64 -d > 'app/conf/app.yml' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'app/conf/db.yml')"
base64 -d > 'app/conf/db.yml' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'files.txt')"
base64 -d > 'files.txt' <<'__B64__'
YXBwL2NvbmYvYXBwLnltbAphcHAvY29uZi9kYi55bWwKYXBwL21haW4ucHkK
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'app/main.py'
chmod 644 'app/logs/app.log'
chmod 644 'app/conf/app.yml'
chmod 644 'app/conf/db.yml'
chmod 644 'files.txt'

# file dates (some tasks depend on them)
chmod 755 'app/conf'
chmod 755 'app/logs'
chmod 755 'app'

echo "Ready: $H"
