#!/usr/bin/env bash
# Setup for DevOps Lab problem: Remove a Dangerous setuid Bit
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'opt'
mkdir -p 'opt/tools'
mkdir -p "$(dirname 'opt/tools/runner')"
base64 -d > 'opt/tools/runner' <<'__B64__'
IyEvYmluL2Jhc2gKZWNobyBydW4K
__B64__

# permissions (files first, then folders from deepest up)
chmod 4755 'opt/tools/runner'

# file dates (some tasks depend on them)
chmod 755 'opt/tools'
chmod 755 'opt'

echo "Ready: $H"
