#!/usr/bin/env bash
# Setup for DevOps Lab problem: Number Every Line
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p "$(dirname 'todo.txt')"
base64 -d > 'todo.txt' <<'__B64__'
cmVuZXcgVExTIGNlcnQKcm90YXRlIERCIHBhc3N3b3JkCnVwZ3JhZGUgTm9kZS5qcwpjbGVhbiBv
bGQgaW1hZ2VzCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'todo.txt'

# file dates (some tasks depend on them)

echo "Ready: $H"
