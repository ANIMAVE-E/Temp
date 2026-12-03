#!/usr/bin/env bash
# Setup for DevOps Lab problem: Flatten Nested Upload Folders
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'uploads'
mkdir -p 'uploads/2026'
mkdir -p 'uploads/misc'
mkdir -p 'uploads/2026/10'
mkdir -p 'uploads/2026/09'
mkdir -p "$(dirname 'uploads/2026/10/notes.txt')"
base64 -d > 'uploads/2026/10/notes.txt' <<'__B64__'
a2VlcAo=
__B64__
mkdir -p "$(dirname 'uploads/2026/10/b.jpg')"
base64 -d > 'uploads/2026/10/b.jpg' <<'__B64__'
Mgo=
__B64__
mkdir -p "$(dirname 'uploads/2026/09/a.jpg')"
base64 -d > 'uploads/2026/09/a.jpg' <<'__B64__'
MQo=
__B64__
mkdir -p "$(dirname 'uploads/misc/c.jpg')"
base64 -d > 'uploads/misc/c.jpg' <<'__B64__'
Mwo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'uploads/2026/10/notes.txt'
chmod 644 'uploads/2026/10/b.jpg'
chmod 644 'uploads/2026/09/a.jpg'
chmod 644 'uploads/misc/c.jpg'

# file dates (some tasks depend on them)
chmod 755 'uploads/2026/09'
chmod 755 'uploads/2026/10'
chmod 755 'uploads/misc'
chmod 755 'uploads/2026'
chmod 755 'uploads'

echo "Ready: $H"
