#!/usr/bin/env bash
# Setup for DevOps Lab problem: Process Files with Spaces in Their Names
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'notes'
mkdir -p "$(dirname 'notes/agenda.txt')"
base64 -d > 'notes/agenda.txt' <<'__B64__'
YWxwaGEgYmV0YQo=
__B64__
mkdir -p "$(dirname 'notes/action items.txt')"
base64 -d > 'notes/action items.txt' <<'__B64__'
eCB5IHogdwo=
__B64__
mkdir -p "$(dirname 'notes/team notes.txt')"
base64 -d > 'notes/team notes.txt' <<'__B64__'
b25lIHR3byB0aHJlZQo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'notes/agenda.txt'
chmod 644 'notes/action items.txt'
chmod 644 'notes/team notes.txt'

# file dates (some tasks depend on them)
chmod 755 'notes'

echo "Ready: $H"
