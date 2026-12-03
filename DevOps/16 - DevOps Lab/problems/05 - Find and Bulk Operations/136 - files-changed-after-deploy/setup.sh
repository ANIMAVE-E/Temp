#!/usr/bin/env bash
# Setup for DevOps Lab problem: Find Files Changed After a Deploy
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'app'
mkdir -p 'app/src'
mkdir -p 'app/conf'
mkdir -p "$(dirname 'app/.deployed')"
: > 'app/.deployed'
mkdir -p "$(dirname 'app/src/util.py')"
: > 'app/src/util.py'
mkdir -p "$(dirname 'app/src/main.py')"
: > 'app/src/main.py'
mkdir -p "$(dirname 'app/conf/app.yml')"
: > 'app/conf/app.yml'

# permissions (files first, then folders from deepest up)
chmod 644 'app/.deployed'
chmod 644 'app/src/util.py'
chmod 644 'app/src/main.py'
chmod 644 'app/conf/app.yml'

# file dates (some tasks depend on them)
touch -h -d @$((NOW - 7200)) 'app/.deployed'
touch -h -d @$((NOW - 3600)) 'app/src/util.py'
touch -h -d @$((NOW - 10800)) 'app/src/main.py'
touch -h -d @$((NOW - 3600)) 'app/conf/app.yml'
chmod 755 'app/conf'
chmod 755 'app/src'
chmod 755 'app'

echo "Ready: $H"
