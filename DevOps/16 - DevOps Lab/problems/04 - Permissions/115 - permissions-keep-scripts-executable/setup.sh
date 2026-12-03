#!/usr/bin/env bash
# Setup for DevOps Lab problem: Reset Permissions but Keep Scripts Executable
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'release'
mkdir -p 'release/bin'
mkdir -p 'release/docs'
mkdir -p 'release/conf'
mkdir -p "$(dirname 'release/bin/start.sh')"
base64 -d > 'release/bin/start.sh' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'release/bin/stop.sh')"
base64 -d > 'release/bin/stop.sh' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'release/docs/README.md')"
base64 -d > 'release/docs/README.md' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'release/conf/app.yml')"
base64 -d > 'release/conf/app.yml' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'release/install.sh')"
base64 -d > 'release/install.sh' <<'__B64__'
eAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 777 'release/bin/start.sh'
chmod 777 'release/bin/stop.sh'
chmod 777 'release/docs/README.md'
chmod 777 'release/conf/app.yml'
chmod 777 'release/install.sh'

# file dates (some tasks depend on them)
chmod 777 'release/conf'
chmod 777 'release/docs'
chmod 777 'release/bin'
chmod 777 'release'

echo "Ready: $H"
