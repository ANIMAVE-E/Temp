#!/usr/bin/env bash
# Setup for DevOps Lab problem: Delete Files with Spaces Safely
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'cache'
mkdir -p 'cache/thumbs'
mkdir -p 'cache/user uploads'
mkdir -p "$(dirname 'cache/user uploads/part one.tmp')"
: > 'cache/user uploads/part one.tmp'
mkdir -p "$(dirname 'cache/user uploads/part two.tmp')"
: > 'cache/user uploads/part two.tmp'
mkdir -p "$(dirname 'cache/thumbs/keep me.png')"
: > 'cache/thumbs/keep me.png'
mkdir -p "$(dirname 'cache/thumbs/t1.tmp')"
: > 'cache/thumbs/t1.tmp'
mkdir -p "$(dirname 'cache/index.db')"
: > 'cache/index.db'

# permissions (files first, then folders from deepest up)
chmod 644 'cache/user uploads/part one.tmp'
chmod 644 'cache/user uploads/part two.tmp'
chmod 644 'cache/thumbs/keep me.png'
chmod 644 'cache/thumbs/t1.tmp'
chmod 644 'cache/index.db'

# file dates (some tasks depend on them)
chmod 755 'cache/user uploads'
chmod 755 'cache/thumbs'
chmod 755 'cache'

echo "Ready: $H"
