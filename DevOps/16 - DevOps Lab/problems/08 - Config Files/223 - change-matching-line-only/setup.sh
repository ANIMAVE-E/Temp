#!/usr/bin/env bash
# Setup for DevOps Lab problem: Change a Value on One Matching Line
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'config'
mkdir -p "$(dirname 'config/upstreams.conf')"
base64 -d > 'config/upstreams.conf' <<'__B64__'
c2VydmVyIHdlYi0xIHdlaWdodD0xCnNlcnZlciB3ZWItMiB3ZWlnaHQ9MQpzZXJ2ZXIgd2ViLTMg
d2VpZ2h0PTEK
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'config/upstreams.conf'

# file dates (some tasks depend on them)
chmod 755 'config'

echo "Ready: $H"
