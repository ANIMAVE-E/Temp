#!/usr/bin/env bash
# Setup for DevOps Lab problem: Add a Server to an Upstream Block
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'config'
mkdir -p "$(dirname 'config/nginx.conf')"
base64 -d > 'config/nginx.conf' <<'__B64__'
dXBzdHJlYW0gYmFja2VuZCB7CiAgICBzZXJ2ZXIgd2ViLTE6ODA4MDsKICAgIHNlcnZlciB3ZWIt
Mjo4MDgwOwogICAgc2VydmVyIHdlYi0zOjgwODA7Cn0KCnNlcnZlciB7CiAgICBsb2NhdGlvbiAv
IHsgcHJveHlfcGFzcyBodHRwOi8vYmFja2VuZDsgfQp9Cg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'config/nginx.conf'

# file dates (some tasks depend on them)
chmod 755 'config'

echo "Ready: $H"
