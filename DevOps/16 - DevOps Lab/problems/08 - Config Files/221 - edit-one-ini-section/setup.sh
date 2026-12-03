#!/usr/bin/env bash
# Setup for DevOps Lab problem: Change a Value in One INI Section
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'config'
mkdir -p "$(dirname 'config/app.ini')"
base64 -d > 'config/app.ini' <<'__B64__'
W3NlcnZlcl0KaG9zdD0wLjAuMC4wCnBvcnQ9ODA4MAoKW2RhdGFiYXNlXQpob3N0PWxvY2FsaG9z
dApwb3J0PTU0MzIKCltjYWNoZV0KaG9zdD1sb2NhbGhvc3QKcG9ydD02Mzc5Cg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'config/app.ini'

# file dates (some tasks depend on them)
chmod 755 'config'

echo "Ready: $H"
