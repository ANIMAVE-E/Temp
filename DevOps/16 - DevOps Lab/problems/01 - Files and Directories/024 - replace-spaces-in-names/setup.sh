#!/usr/bin/env bash
# Setup for DevOps Lab problem: Remove Spaces from File Names
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'photos'
mkdir -p "$(dirname 'photos/Team Lunch.jpg')"
base64 -d > 'photos/Team Lunch.jpg' <<'__B64__'
MQo=
__B64__
mkdir -p "$(dirname 'photos/New Desk Setup.png')"
base64 -d > 'photos/New Desk Setup.png' <<'__B64__'
Mwo=
__B64__
mkdir -p "$(dirname 'photos/Office Party 2026.jpg')"
base64 -d > 'photos/Office Party 2026.jpg' <<'__B64__'
Mgo=
__B64__
mkdir -p "$(dirname 'photos/logo.png')"
base64 -d > 'photos/logo.png' <<'__B64__'
NAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'photos/Team Lunch.jpg'
chmod 644 'photos/New Desk Setup.png'
chmod 644 'photos/Office Party 2026.jpg'
chmod 644 'photos/logo.png'

# file dates (some tasks depend on them)
chmod 755 'photos'

echo "Ready: $H"
