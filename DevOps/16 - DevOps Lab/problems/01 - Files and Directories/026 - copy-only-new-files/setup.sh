#!/usr/bin/env bash
# Setup for DevOps Lab problem: Copy Only Files That Are Missing
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'store'
mkdir -p 'incoming'
mkdir -p "$(dirname 'incoming/d.txt')"
base64 -d > 'incoming/d.txt' <<'__B64__'
aW5jb21pbmcgZC50eHQK
__B64__
mkdir -p "$(dirname 'incoming/c.txt')"
base64 -d > 'incoming/c.txt' <<'__B64__'
aW5jb21pbmcgYy50eHQK
__B64__
mkdir -p "$(dirname 'incoming/a.txt')"
base64 -d > 'incoming/a.txt' <<'__B64__'
aW5jb21pbmcgYS50eHQK
__B64__
mkdir -p "$(dirname 'incoming/b.txt')"
base64 -d > 'incoming/b.txt' <<'__B64__'
aW5jb21pbmcgYi50eHQK
__B64__
mkdir -p "$(dirname 'store/c.txt')"
base64 -d > 'store/c.txt' <<'__B64__'
c3RvcmUgYy50eHQgKG5ld2VyKQo=
__B64__
mkdir -p "$(dirname 'store/a.txt')"
base64 -d > 'store/a.txt' <<'__B64__'
c3RvcmUgYS50eHQgKG5ld2VyKQo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'incoming/d.txt'
chmod 644 'incoming/c.txt'
chmod 644 'incoming/a.txt'
chmod 644 'incoming/b.txt'
chmod 644 'store/c.txt'
chmod 644 'store/a.txt'

# file dates (some tasks depend on them)
chmod 755 'incoming'
chmod 755 'store'

echo "Ready: $H"
