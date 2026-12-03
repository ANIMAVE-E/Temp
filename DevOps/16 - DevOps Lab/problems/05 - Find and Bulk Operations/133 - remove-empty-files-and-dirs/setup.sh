#!/usr/bin/env bash
# Setup for DevOps Lab problem: Remove Empty Files and Folders
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'workspace'
mkdir -p 'workspace/a'
mkdir -p 'workspace/d'
mkdir -p 'workspace/c'
mkdir -p 'workspace/a/b'
mkdir -p 'workspace/d/e'
mkdir -p 'workspace/keep'
mkdir -p "$(dirname 'workspace/a/b/empty1')"
: > 'workspace/a/b/empty1'
mkdir -p "$(dirname 'workspace/keep/file.txt')"
base64 -d > 'workspace/keep/file.txt' <<'__B64__'
ZGF0YQo=
__B64__
mkdir -p "$(dirname 'workspace/c/empty2')"
: > 'workspace/c/empty2'

# permissions (files first, then folders from deepest up)
chmod 644 'workspace/a/b/empty1'
chmod 644 'workspace/keep/file.txt'
chmod 644 'workspace/c/empty2'

# file dates (some tasks depend on them)
chmod 755 'workspace/keep'
chmod 755 'workspace/d/e'
chmod 755 'workspace/a/b'
chmod 755 'workspace/c'
chmod 755 'workspace/d'
chmod 755 'workspace/a'
chmod 755 'workspace'

echo "Ready: $H"
