#!/usr/bin/env bash
# Setup for DevOps Lab problem: Extract an Archive
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'downloads'
mkdir -p "$(dirname 'downloads/release.tar.gz')"
base64 -d > 'downloads/release.tar.gz' <<'__B64__'
H4sIAI+eEWsAA+3WsW7CMBAGYM99ClfdU599tlkYkMrIwhukEApSS6KEvn8dIKIKQgiETVX+b3Hk
5Sz9vovr4rPIm+JVRKQCb61Q5ByxO6wHgqxRbMhr8mHfM3shbcxDdb6bTV5LmaLUX1Tv839fraPd
gYvzJ9UuyD+B3/nnVRWlRhuwYz6dvzb9/D1ZIVWU0/Q8eP4vz9vom6UsZstShivwdO8jQUJd/0/H
o7fJOPuaR6hxtv/JHfV/GAno/wSmu/wlZzpTaP2H0/X/rFwvVh9xnoBXvP88Md5/KfTyD///rP28
aY3z81/38tfGMOZ/ClVZb4YDNcDsBwAAAAAAAAAAAAD4P34A1+23oAAoAAA=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'downloads/release.tar.gz'

# file dates (some tasks depend on them)
chmod 755 'downloads'

echo "Ready: $H"
