#!/usr/bin/env bash
# Setup for DevOps Lab problem: Rename Every .txt File to .md
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'docs'
mkdir -p 'docs/api'
mkdir -p 'docs/guides'
mkdir -p "$(dirname 'docs/api/orders.txt')"
base64 -d > 'docs/api/orders.txt' <<'__B64__'
IyBkb2NzL2FwaS9vcmRlcnMudHh0Cg==
__B64__
mkdir -p "$(dirname 'docs/api/schema.json')"
base64 -d > 'docs/api/schema.json' <<'__B64__'
a2VlcAo=
__B64__
mkdir -p "$(dirname 'docs/guides/deploy.txt')"
base64 -d > 'docs/guides/deploy.txt' <<'__B64__'
IyBkb2NzL2d1aWRlcy9kZXBsb3kudHh0Cg==
__B64__
mkdir -p "$(dirname 'docs/guides/rollback.txt')"
base64 -d > 'docs/guides/rollback.txt' <<'__B64__'
IyBkb2NzL2d1aWRlcy9yb2xsYmFjay50eHQK
__B64__
mkdir -p "$(dirname 'docs/setup.txt')"
base64 -d > 'docs/setup.txt' <<'__B64__'
IyBkb2NzL3NldHVwLnR4dAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'docs/api/orders.txt'
chmod 644 'docs/api/schema.json'
chmod 644 'docs/guides/deploy.txt'
chmod 644 'docs/guides/rollback.txt'
chmod 644 'docs/setup.txt'

# file dates (some tasks depend on them)
chmod 755 'docs/guides'
chmod 755 'docs/api'
chmod 755 'docs'

echo "Ready: $H"
