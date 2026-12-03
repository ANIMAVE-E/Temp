#!/usr/bin/env bash
# Setup for DevOps Lab problem: Delete a Build Cache Directory
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'tmp'
mkdir -p 'tmp/build-cache'
mkdir -p 'tmp/build-cache/meta'
mkdir -p 'tmp/build-cache/objects'
mkdir -p 'tmp/build-cache/objects/b2'
mkdir -p 'tmp/build-cache/objects/a1'
mkdir -p "$(dirname 'tmp/build-cache/meta/index')"
base64 -d > 'tmp/build-cache/meta/index' <<'__B64__'
ZGF0YQo=
__B64__
mkdir -p "$(dirname 'tmp/build-cache/objects/b2/y')"
base64 -d > 'tmp/build-cache/objects/b2/y' <<'__B64__'
ZGF0YQo=
__B64__
mkdir -p "$(dirname 'tmp/build-cache/objects/a1/x')"
base64 -d > 'tmp/build-cache/objects/a1/x' <<'__B64__'
ZGF0YQo=
__B64__
mkdir -p "$(dirname 'tmp/keep.txt')"
base64 -d > 'tmp/keep.txt' <<'__B64__'
ZG8gbm90IGRlbGV0ZQo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'tmp/build-cache/meta/index'
chmod 644 'tmp/build-cache/objects/b2/y'
chmod 644 'tmp/build-cache/objects/a1/x'
chmod 644 'tmp/keep.txt'

# file dates (some tasks depend on them)
chmod 755 'tmp/build-cache/objects/a1'
chmod 755 'tmp/build-cache/objects/b2'
chmod 755 'tmp/build-cache/objects'
chmod 755 'tmp/build-cache/meta'
chmod 755 'tmp/build-cache'
chmod 755 'tmp'

echo "Ready: $H"
