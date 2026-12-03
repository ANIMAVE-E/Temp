#!/usr/bin/env bash
# Setup for DevOps Lab problem: Find Directories Anyone Can Write To
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'srv'
mkdir -p 'srv/cache'
mkdir -p 'srv/static'
mkdir -p 'srv/uploads'
mkdir -p 'srv/uploads/tmp'

# permissions (files first, then folders from deepest up)

# file dates (some tasks depend on them)
chmod 1777 'srv/uploads/tmp'
chmod 777 'srv/uploads'
chmod 755 'srv/static'
chmod 777 'srv/cache'
chmod 755 'srv'

echo "Ready: $H"
