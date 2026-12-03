#!/usr/bin/env bash
# Setup for DevOps Lab problem: Make a Script Fail Fast
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p "$(dirname 'pipeline.sh')"
base64 -d > 'pipeline.sh' <<'__B64__'
IyEvYmluL2Jhc2gKZWNobyBzdGVwMSA+IHN0ZXAxLmRvbmUKZ3JlcCBuZWVkbGUgbWlzc2luZy1m
aWxlLnR4dCB8IHNvcnQgPiBzdGVwMi5vdXQKZWNobyBzdGVwMyA+IHN0ZXAzLmRvbmUK
__B64__

# permissions (files first, then folders from deepest up)
chmod 755 'pipeline.sh'

# file dates (some tasks depend on them)

echo "Ready: $H"
