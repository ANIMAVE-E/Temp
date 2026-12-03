#!/usr/bin/env bash
# Setup for DevOps Lab problem: Make Aliases Work in a Script
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'bin'
mkdir -p "$(dirname '.bash_aliases')"
base64 -d > '.bash_aliases' <<'__B64__'
YWxpYXMgdG9kYXk9J2RhdGUgKyVGJwo=
__B64__
mkdir -p "$(dirname 'bin/report')"
base64 -d > 'bin/report' <<'__B64__'
IyEvYmluL2Jhc2gKdG9kYXkK
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 '.bash_aliases'
chmod 755 'bin/report'

# file dates (some tasks depend on them)
chmod 755 'bin'

echo "Ready: $H"
