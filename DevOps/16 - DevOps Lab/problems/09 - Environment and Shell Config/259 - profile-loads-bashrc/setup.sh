#!/usr/bin/env bash
# Setup for DevOps Lab problem: Load .bashrc from .profile
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p "$(dirname '.profile')"
base64 -d > '.profile' <<'__B64__'
IyB+Ly5wcm9maWxlCmV4cG9ydCBQQVRIPSIvdXNyL2xvY2FsL2JpbjokUEFUSCIK
__B64__
mkdir -p "$(dirname '.bashrc')"
base64 -d > '.bashrc' <<'__B64__'
ZXhwb3J0IEZST01fQkFTSFJDPXllcwo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 '.profile'
chmod 644 '.bashrc'

# file dates (some tasks depend on them)

echo "Ready: $H"
