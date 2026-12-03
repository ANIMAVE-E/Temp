#!/usr/bin/env bash
# Setup for DevOps Lab problem: Copy a Tree and Keep Its Permissions
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'deploy'
mkdir -p 'deploy/bin'
mkdir -p 'deploy/conf'
mkdir -p "$(dirname 'deploy/bin/stop')"
base64 -d > 'deploy/bin/stop' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'deploy/bin/start')"
base64 -d > 'deploy/bin/start' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'deploy/conf/app.yml')"
base64 -d > 'deploy/conf/app.yml' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'deploy/conf/secret.env')"
base64 -d > 'deploy/conf/secret.env' <<'__B64__'
eAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 700 'deploy/bin/stop'
chmod 700 'deploy/bin/start'
chmod 640 'deploy/conf/app.yml'
chmod 600 'deploy/conf/secret.env'

# file dates (some tasks depend on them)
chmod 755 'deploy/conf'
chmod 750 'deploy/bin'
chmod 755 'deploy'

echo "Ready: $H"
