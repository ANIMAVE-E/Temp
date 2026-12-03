#!/usr/bin/env bash
# Setup for DevOps Lab problem: Write a Log Rotation Script
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'logs'
mkdir -p "$(dirname 'logs/app.log.1')"
base64 -d > 'logs/app.log.1' <<'__B64__'
ZGF5MQo=
__B64__
mkdir -p "$(dirname 'logs/app.log.3')"
base64 -d > 'logs/app.log.3' <<'__B64__'
ZGF5Mwo=
__B64__
mkdir -p "$(dirname 'logs/web.log')"
base64 -d > 'logs/web.log' <<'__B64__'
d2ViCg==
__B64__
mkdir -p "$(dirname 'logs/app.log')"
base64 -d > 'logs/app.log' <<'__B64__'
dG9kYXkK
__B64__
mkdir -p "$(dirname 'logs/app.log.2')"
base64 -d > 'logs/app.log.2' <<'__B64__'
ZGF5Mgo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'logs/app.log.1'
chmod 644 'logs/app.log.3'
chmod 644 'logs/web.log'
chmod 644 'logs/app.log'
chmod 644 'logs/app.log.2'

# file dates (some tasks depend on them)
chmod 755 'logs'

echo "Ready: $H"
