#!/usr/bin/env bash
# Setup for DevOps Lab problem: Count Errors per Log File
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'logs'
mkdir -p "$(dirname 'logs/api.log')"
base64 -d > 'logs/api.log' <<'__B64__'
SU5GTyB1cApFUlJPUiBkYiBkb3duCkVSUk9SIGRiIGRvd24KSU5GTyBvawpFUlJPUiB0aW1lb3V0
Cg==
__B64__
mkdir -p "$(dirname 'logs/worker.log')"
base64 -d > 'logs/worker.log' <<'__B64__'
RVJST1Igam9iIGNyYXNoZWQKSU5GTyByZXRyeQpFUlJPUiBqb2IgY3Jhc2hlZCBhZ2Fpbgo=
__B64__
mkdir -p "$(dirname 'logs/web.log')"
base64 -d > 'logs/web.log' <<'__B64__'
SU5GTyB1cApJTkZPIG9rCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'logs/api.log'
chmod 644 'logs/worker.log'
chmod 644 'logs/web.log'

# file dates (some tasks depend on them)
chmod 755 'logs'

echo "Ready: $H"
