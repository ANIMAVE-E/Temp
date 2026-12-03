#!/usr/bin/env bash
# Setup for DevOps Lab problem: Copy Permissions from Another File
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'bin'
mkdir -p "$(dirname 'bin/template.sh')"
base64 -d > 'bin/template.sh' <<'__B64__'
IyEvYmluL2Jhc2gK
__B64__
mkdir -p "$(dirname 'bin/new-job.sh')"
base64 -d > 'bin/new-job.sh' <<'__B64__'
IyEvYmluL2Jhc2gK
__B64__

# permissions (files first, then folders from deepest up)
chmod 750 'bin/template.sh'
chmod 604 'bin/new-job.sh'

# file dates (some tasks depend on them)
chmod 755 'bin'

echo "Ready: $H"
