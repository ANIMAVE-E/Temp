#!/usr/bin/env bash
# Setup for DevOps Lab problem: Show Only the Active Settings
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'etc'
mkdir -p "$(dirname 'etc/redis.conf')"
base64 -d > 'etc/redis.conf' <<'__B64__'
IyBSZWRpcyBjb25maWcKIyBiaW5kIHRvIGFsbCBpbnRlcmZhY2VzCmJpbmQgMC4wLjAuMAojIGRl
ZmF1bHQgcG9ydApwb3J0IDYzNzkKbWF4bWVtb3J5IDI1Nm1iCiMgZXZpY3Rpb24gcG9saWN5Cm1h
eG1lbW9yeS1wb2xpY3kgYWxsa2V5cy1scnUK
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'etc/redis.conf'

# file dates (some tasks depend on them)
chmod 755 'etc'

echo "Ready: $H"
