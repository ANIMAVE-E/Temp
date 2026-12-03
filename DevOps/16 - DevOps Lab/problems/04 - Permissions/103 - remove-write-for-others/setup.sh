#!/usr/bin/env bash
# Setup for DevOps Lab problem: Remove Write Access for Group and Others
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'shared'
mkdir -p "$(dirname 'shared/d.txt')"
base64 -d > 'shared/d.txt' <<'__B64__'
ZAo=
__B64__
mkdir -p "$(dirname 'shared/c.txt')"
base64 -d > 'shared/c.txt' <<'__B64__'
Ywo=
__B64__
mkdir -p "$(dirname 'shared/a.txt')"
base64 -d > 'shared/a.txt' <<'__B64__'
YQo=
__B64__
mkdir -p "$(dirname 'shared/b.txt')"
base64 -d > 'shared/b.txt' <<'__B64__'
Ygo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 600 'shared/d.txt'
chmod 664 'shared/c.txt'
chmod 666 'shared/a.txt'
chmod 777 'shared/b.txt'

# file dates (some tasks depend on them)
chmod 755 'shared'

echo "Ready: $H"
