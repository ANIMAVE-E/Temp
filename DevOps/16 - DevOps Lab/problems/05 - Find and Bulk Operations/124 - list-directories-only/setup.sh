#!/usr/bin/env bash
# Setup for DevOps Lab problem: List Only Directories
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'project'
mkdir -p 'project/src'
mkdir -p 'project/docs'
mkdir -p 'project/tests'
mkdir -p 'project/src/api'
mkdir -p 'project/src/models'
mkdir -p "$(dirname 'project/tests/test_api.py')"
: > 'project/tests/test_api.py'
mkdir -p "$(dirname 'project/README.md')"
: > 'project/README.md'
mkdir -p "$(dirname 'project/src/api/routes.py')"
: > 'project/src/api/routes.py'

# permissions (files first, then folders from deepest up)
chmod 644 'project/tests/test_api.py'
chmod 644 'project/README.md'
chmod 644 'project/src/api/routes.py'

# file dates (some tasks depend on them)
chmod 755 'project/src/models'
chmod 755 'project/src/api'
chmod 755 'project/tests'
chmod 755 'project/docs'
chmod 755 'project/src'
chmod 755 'project'

echo "Ready: $H"
