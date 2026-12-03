#!/usr/bin/env bash
# Setup for DevOps Lab problem: Read a Key from a Config File
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p "$(dirname 'app.conf')"
base64 -d > 'app.conf' <<'__B64__'
IyBhcHAKaG9zdD0wLjAuMC4wCnBvcnQ9ODA4MApkYl91cmw9cG9zdGdyZXM6Ly9kYi5pbnRlcm5h
bDo1NDMyL2FwcAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'app.conf'

# file dates (some tasks depend on them)

echo "Ready: $H"
