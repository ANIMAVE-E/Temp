#!/usr/bin/env bash
# Setup for DevOps Lab problem: Replace a Hostname in Every Line
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'deploy'
mkdir -p "$(dirname 'deploy/hosts.txt')"
base64 -d > 'deploy/hosts.txt' <<'__B64__'
YXBpPXN0YWdpbmcuZXhhbXBsZS5jb20Kd2ViPXN0YWdpbmcuZXhhbXBsZS5jb20sY2RuLnN0YWdp
bmcuZXhhbXBsZS5jb20KZGI9ZGIuaW50ZXJuYWwKbWlycm9yPXN0YWdpbmcuZXhhbXBsZS5jb20g
c3RhZ2luZy5leGFtcGxlLmNvbQo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'deploy/hosts.txt'

# file dates (some tasks depend on them)
chmod 755 'deploy'

echo "Ready: $H"
