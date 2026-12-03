#!/usr/bin/env bash
# Setup for DevOps Lab problem: Swap in a New Config Directory
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'config'
mkdir -p 'config.new'
mkdir -p "$(dirname 'config.new/app.yml')"
base64 -d > 'config.new/app.yml' <<'__B64__'
dmVyc2lvbjogMgo=
__B64__
mkdir -p "$(dirname 'config/app.yml')"
base64 -d > 'config/app.yml' <<'__B64__'
dmVyc2lvbjogMQo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'config.new/app.yml'
chmod 644 'config/app.yml'

# file dates (some tasks depend on them)
chmod 755 'config.new'
chmod 755 'config'

echo "Ready: $H"
