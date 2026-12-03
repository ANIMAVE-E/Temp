#!/usr/bin/env bash
# Setup for DevOps Lab problem: Count Lines in Every Log
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'logs'
mkdir -p "$(dirname 'logs/api.log')"
base64 -d > 'logs/api.log' <<'__B64__'
MQoyCjMKNAo1Cg==
__B64__
mkdir -p "$(dirname 'logs/cron.log')"
base64 -d > 'logs/cron.log' <<'__B64__'
MQoyCg==
__B64__
mkdir -p "$(dirname 'logs/notes.txt')"
base64 -d > 'logs/notes.txt' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'logs/web.log')"
base64 -d > 'logs/web.log' <<'__B64__'
MQoyCjMKNAo1CjYKNwo4CjkKMTAKMTEKMTIK
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'logs/api.log'
chmod 644 'logs/cron.log'
chmod 644 'logs/notes.txt'
chmod 644 'logs/web.log'

# file dates (some tasks depend on them)
chmod 755 'logs'

echo "Ready: $H"
