#!/usr/bin/env bash
# Setup for DevOps Lab problem: Add Owner Execute with Symbolic Mode
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'scripts'
mkdir -p "$(dirname 'scripts/test.sh')"
base64 -d > 'scripts/test.sh' <<'__B64__'
IyEvYmluL2Jhc2gKZWNobyB0ZXN0LnNoCg==
__B64__
mkdir -p "$(dirname 'scripts/build.sh')"
base64 -d > 'scripts/build.sh' <<'__B64__'
IyEvYmluL2Jhc2gKZWNobyBidWlsZC5zaAo=
__B64__
mkdir -p "$(dirname 'scripts/release.sh')"
base64 -d > 'scripts/release.sh' <<'__B64__'
IyEvYmluL2Jhc2gKZWNobyByZWxlYXNlLnNoCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 640 'scripts/test.sh'
chmod 640 'scripts/build.sh'
chmod 640 'scripts/release.sh'

# file dates (some tasks depend on them)
chmod 755 'scripts'

echo "Ready: $H"
