#!/usr/bin/env bash
# Setup for DevOps Lab problem: Add a Header Line to Every Script
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'scripts'
mkdir -p 'scripts/db'
mkdir -p 'scripts/deploy'
mkdir -p "$(dirname 'scripts/db/backup.sh')"
base64 -d > 'scripts/db/backup.sh' <<'__B64__'
IyEvYmluL2Jhc2gKZWNobyBzY3JpcHRzL2RiL2JhY2t1cC5zaAo=
__B64__
mkdir -p "$(dirname 'scripts/deploy/up.sh')"
base64 -d > 'scripts/deploy/up.sh' <<'__B64__'
IyEvYmluL2Jhc2gKZWNobyBzY3JpcHRzL2RlcGxveS91cC5zaAo=
__B64__
mkdir -p "$(dirname 'scripts/deploy/down.sh')"
base64 -d > 'scripts/deploy/down.sh' <<'__B64__'
IyEvYmluL2Jhc2gKZWNobyBzY3JpcHRzL2RlcGxveS9kb3duLnNoCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'scripts/db/backup.sh'
chmod 644 'scripts/deploy/up.sh'
chmod 644 'scripts/deploy/down.sh'

# file dates (some tasks depend on them)
chmod 755 'scripts/deploy'
chmod 755 'scripts/db'
chmod 755 'scripts'

echo "Ready: $H"
