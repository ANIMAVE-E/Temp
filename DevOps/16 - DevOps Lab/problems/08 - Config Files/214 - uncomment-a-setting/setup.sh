#!/usr/bin/env bash
# Setup for DevOps Lab problem: Enable a Commented Setting
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'config'
mkdir -p "$(dirname 'config/server.conf')"
base64 -d > 'config/server.conf' <<'__B64__'
IyBzZXJ2ZXIKI2d6aXBfbGV2ZWw9NgojY29tcHJlc3Npb249b24Ka2VlcGFsaXZlPTY1CiN0bHM9
b2ZmCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'config/server.conf'

# file dates (some tasks depend on them)
chmod 755 'config'

echo "Ready: $H"
