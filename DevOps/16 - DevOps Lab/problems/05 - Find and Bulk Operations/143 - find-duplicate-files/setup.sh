#!/usr/bin/env bash
# Setup for DevOps Lab problem: Find Duplicate Files by Content
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'photos'
mkdir -p 'photos/2025'
mkdir -p 'photos/backup'
mkdir -p "$(dirname 'photos/2025/team.jpg')"
base64 -d > 'photos/2025/team.jpg' <<'__B64__'
dGVhbQo=
__B64__
mkdir -p "$(dirname 'photos/2025/sunset.jpg')"
base64 -d > 'photos/2025/sunset.jpg' <<'__B64__'
c3Vuc2V0Cg==
__B64__
mkdir -p "$(dirname 'photos/team-final.jpg')"
base64 -d > 'photos/team-final.jpg' <<'__B64__'
dGVhbQo=
__B64__
mkdir -p "$(dirname 'photos/backup/IMG_001.jpg')"
base64 -d > 'photos/backup/IMG_001.jpg' <<'__B64__'
c3Vuc2V0Cg==
__B64__
mkdir -p "$(dirname 'photos/backup/team-copy.jpg')"
base64 -d > 'photos/backup/team-copy.jpg' <<'__B64__'
dGVhbQo=
__B64__
mkdir -p "$(dirname 'photos/logo.png')"
base64 -d > 'photos/logo.png' <<'__B64__'
bG9nbwo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'photos/2025/team.jpg'
chmod 644 'photos/2025/sunset.jpg'
chmod 644 'photos/team-final.jpg'
chmod 644 'photos/backup/IMG_001.jpg'
chmod 644 'photos/backup/team-copy.jpg'
chmod 644 'photos/logo.png'

# file dates (some tasks depend on them)
chmod 755 'photos/backup'
chmod 755 'photos/2025'
chmod 755 'photos'

echo "Ready: $H"
