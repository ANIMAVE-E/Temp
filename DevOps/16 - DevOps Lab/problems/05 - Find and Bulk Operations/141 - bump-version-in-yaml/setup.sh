#!/usr/bin/env bash
# Setup for DevOps Lab problem: Update a Version String in YAML Files
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'charts'
mkdir -p 'charts/web'
mkdir -p 'charts/api'
mkdir -p 'charts/api/templates'
mkdir -p "$(dirname 'charts/web/meta.json')"
base64 -d > 'charts/web/meta.json' <<'__B64__'
eyJ2IjoiMS40LjIifQo=
__B64__
mkdir -p "$(dirname 'charts/web/Chart.yml')"
base64 -d > 'charts/web/Chart.yml' <<'__B64__'
dmVyc2lvbjogMS40LjIK
__B64__
mkdir -p "$(dirname 'charts/api/templates/deploy.yml')"
base64 -d > 'charts/api/templates/deploy.yml' <<'__B64__'
aW1hZ2U6IHNob3AvYXBpOjEuNC4yCg==
__B64__
mkdir -p "$(dirname 'charts/api/Chart.yml')"
base64 -d > 'charts/api/Chart.yml' <<'__B64__'
dmVyc2lvbjogMS40LjIK
__B64__
mkdir -p "$(dirname 'charts/api/NOTES.txt')"
base64 -d > 'charts/api/NOTES.txt' <<'__B64__'
cmVsZWFzZWQgMS40LjIgbGFzdCB3ZWVrCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'charts/web/meta.json'
chmod 644 'charts/web/Chart.yml'
chmod 644 'charts/api/templates/deploy.yml'
chmod 644 'charts/api/Chart.yml'
chmod 644 'charts/api/NOTES.txt'

# file dates (some tasks depend on them)
chmod 755 'charts/api/templates'
chmod 755 'charts/api'
chmod 755 'charts/web'
chmod 755 'charts'

echo "Ready: $H"
