#!/usr/bin/env bash
# Setup for DevOps Lab problem: Find Files with the setuid Bit
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'opt'
mkdir -p 'opt/bin'
mkdir -p 'opt/tools'
mkdir -p "$(dirname 'opt/bin/report')"
base64 -d > 'opt/bin/report' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'opt/bin/runner')"
base64 -d > 'opt/bin/runner' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'opt/tools/ping-helper')"
base64 -d > 'opt/tools/ping-helper' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'opt/tools/backup')"
base64 -d > 'opt/tools/backup' <<'__B64__'
eAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 755 'opt/bin/report'
chmod 4755 'opt/bin/runner'
chmod 4755 'opt/tools/ping-helper'
chmod 755 'opt/tools/backup'

# file dates (some tasks depend on them)
chmod 755 'opt/tools'
chmod 755 'opt/bin'
chmod 755 'opt'

echo "Ready: $H"
