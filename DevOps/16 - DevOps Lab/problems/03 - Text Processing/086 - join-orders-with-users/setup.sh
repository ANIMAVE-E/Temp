#!/usr/bin/env bash
# Setup for DevOps Lab problem: Join Two Files by Key
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'data'
mkdir -p "$(dirname 'data/users.csv')"
base64 -d > 'data/users.csv' <<'__B64__'
MSxBc2hhCjIsQmlsYWwKMyxDaGFydQo0LERldgo=
__B64__
mkdir -p "$(dirname 'data/orders.csv')"
base64 -d > 'data/orders.csv' <<'__B64__'
NTAxLDMsMTIwMAo1MDIsMSw0NTAKNTAzLDQsMzIwMAo1MDQsMSw4MAo1MDUsMiw2NDAK
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'data/users.csv'
chmod 644 'data/orders.csv'

# file dates (some tasks depend on them)
chmod 755 'data'

echo "Ready: $H"
