#!/usr/bin/env bash
# Setup for DevOps Lab problem: Clean Temporary Build Files
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'build'
mkdir -p 'build/tmp'
mkdir -p 'build/cache'
mkdir -p 'build/tmp/stage'
mkdir -p "$(dirname 'build/tmp/stage/b.o')"
base64 -d > 'build/tmp/stage/b.o' <<'__B64__'
eQo=
__B64__
mkdir -p "$(dirname 'build/tmp/a.o')"
base64 -d > 'build/tmp/a.o' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'build/out.bin')"
base64 -d > 'build/out.bin' <<'__B64__'
YmluCg==
__B64__
mkdir -p "$(dirname 'build/cache/chunk2.tmp')"
base64 -d > 'build/cache/chunk2.tmp' <<'__B64__'
dAo=
__B64__
mkdir -p "$(dirname 'build/cache/index.json')"
base64 -d > 'build/cache/index.json' <<'__B64__'
e30K
__B64__
mkdir -p "$(dirname 'build/cache/chunk3.tmp')"
base64 -d > 'build/cache/chunk3.tmp' <<'__B64__'
dAo=
__B64__
mkdir -p "$(dirname 'build/cache/chunk1.tmp')"
base64 -d > 'build/cache/chunk1.tmp' <<'__B64__'
dAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'build/tmp/stage/b.o'
chmod 644 'build/tmp/a.o'
chmod 644 'build/out.bin'
chmod 644 'build/cache/chunk2.tmp'
chmod 644 'build/cache/index.json'
chmod 644 'build/cache/chunk3.tmp'
chmod 644 'build/cache/chunk1.tmp'

# file dates (some tasks depend on them)
chmod 755 'build/tmp/stage'
chmod 755 'build/cache'
chmod 755 'build/tmp'
chmod 755 'build'

echo "Ready: $H"
