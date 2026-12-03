#!/usr/bin/env bash
# Setup for DevOps Lab problem: Override Defaults with Production Values
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'config'
mkdir -p "$(dirname 'config/defaults.env')"
base64 -d > 'config/defaults.env' <<'__B64__'
TE9HX0xFVkVMPWluZm8KUE9SVD04MDgwCldPUktFUlM9MgpDQUNIRT1tZW1vcnkK
__B64__
mkdir -p "$(dirname 'config/prod.env')"
base64 -d > 'config/prod.env' <<'__B64__'
V09SS0VSUz04CkNBQ0hFPXJlZGlzClNFTlRSWV9EU049aHR0cHM6Ly9zZW50cnkuZXhhbXBsZS8x
Cg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'config/defaults.env'
chmod 644 'config/prod.env'

# file dates (some tasks depend on them)
chmod 755 'config'

echo "Ready: $H"
