#!/usr/bin/env bash
# Setup for DevOps Lab problem: Make Absolute Symlinks Relative
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'deploy'
mkdir -p 'shared'
mkdir -p "$(dirname 'shared/db.conf')"
base64 -d > 'shared/db.conf' <<'__B64__'
ZGIuY29uZgo=
__B64__
mkdir -p "$(dirname 'shared/app.conf')"
base64 -d > 'shared/app.conf' <<'__B64__'
YXBwLmNvbmYK
__B64__
mkdir -p "$(dirname 'shared/cache.conf')"
base64 -d > 'shared/cache.conf' <<'__B64__'
Y2FjaGUuY29uZgo=
__B64__
mkdir -p "$(dirname 'deploy/db.conf')"
ln -sfn '/tmp/home/shared/db.conf' 'deploy/db.conf'
mkdir -p "$(dirname 'deploy/app.conf')"
ln -sfn '/tmp/home/shared/app.conf' 'deploy/app.conf'
mkdir -p "$(dirname 'deploy/cache.conf')"
ln -sfn '/tmp/home/shared/cache.conf' 'deploy/cache.conf'

# permissions (files first, then folders from deepest up)
chmod 644 'shared/db.conf'
chmod 644 'shared/app.conf'
chmod 644 'shared/cache.conf'

# file dates (some tasks depend on them)
chmod 755 'shared'
chmod 755 'deploy'

echo "Ready: $H"
