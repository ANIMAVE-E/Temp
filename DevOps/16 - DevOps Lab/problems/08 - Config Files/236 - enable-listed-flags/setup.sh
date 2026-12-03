#!/usr/bin/env bash
# Setup for DevOps Lab problem: Turn On a List of Feature Flags
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'config'
mkdir -p "$(dirname 'config/flags.conf')"
base64 -d > 'config/flags.conf' <<'__B64__'
c2VhcmNoPW9mZgpkYXJrX21vZGU9b2ZmCmJldGFfY2hlY2tvdXQ9b2ZmCm5ld19wcmljaW5nPW9m
ZgpyZWNvbW1lbmRhdGlvbnM9b2ZmCg==
__B64__
mkdir -p "$(dirname 'enable.txt')"
base64 -d > 'enable.txt' <<'__B64__'
ZGFya19tb2RlCm5ld19wcmljaW5nCnJlY29tbWVuZGF0aW9ucwo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'config/flags.conf'
chmod 644 'enable.txt'

# file dates (some tasks depend on them)
chmod 755 'config'

echo "Ready: $H"
