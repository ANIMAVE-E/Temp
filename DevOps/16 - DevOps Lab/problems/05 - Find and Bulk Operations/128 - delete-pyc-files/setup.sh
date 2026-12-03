#!/usr/bin/env bash
# Setup for DevOps Lab problem: Delete Compiled Python Files
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'app'
mkdir -p 'app/api'
mkdir -p 'app/core'
mkdir -p "$(dirname 'app/main.py')"
: > 'app/main.py'
mkdir -p "$(dirname 'app/api/routes.pyc')"
: > 'app/api/routes.pyc'
mkdir -p "$(dirname 'app/api/routes.py')"
: > 'app/api/routes.py'
mkdir -p "$(dirname 'app/core/db.pyc')"
: > 'app/core/db.pyc'
mkdir -p "$(dirname 'app/core/db.py')"
: > 'app/core/db.py'
mkdir -p "$(dirname 'app/main.pyc')"
: > 'app/main.pyc'

# permissions (files first, then folders from deepest up)
chmod 644 'app/main.py'
chmod 644 'app/api/routes.pyc'
chmod 644 'app/api/routes.py'
chmod 644 'app/core/db.pyc'
chmod 644 'app/core/db.py'
chmod 644 'app/main.pyc'

# file dates (some tasks depend on them)
chmod 755 'app/core'
chmod 755 'app/api'
chmod 755 'app'

echo "Ready: $H"
