#!/usr/bin/env bash
# Setup for DevOps Lab problem: Change the Listening Port
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'config'
mkdir -p "$(dirname 'config/app.conf')"
base64 -d > 'config/app.conf' <<'__B64__'
IyBhcHAgc2V0dGluZ3MKaG9zdD0wLjAuMC4wCnBvcnQ9ODA4MAp3b3JrZXJzPTQKbG9nX2xldmVs
PWluZm8K
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'config/app.conf'

# file dates (some tasks depend on them)
chmod 755 'config'

echo "Ready: $H"
