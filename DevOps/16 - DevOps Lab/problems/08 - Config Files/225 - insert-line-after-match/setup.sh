#!/usr/bin/env bash
# Setup for DevOps Lab problem: Insert a Line After a Match
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'config'
mkdir -p "$(dirname 'config/site.conf')"
base64 -d > 'config/site.conf' <<'__B64__'
c2VydmVyIHsKICAgIGxpc3RlbiA4MDsKICAgIGxvY2F0aW9uIC8gewogICAgICAgIHByb3h5X3Bh
c3MgaHR0cDovL2JhY2tlbmQ7CiAgICAgICAgcHJveHlfc2V0X2hlYWRlciBIb3N0ICRob3N0Owog
ICAgfQp9Cg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'config/site.conf'

# file dates (some tasks depend on them)
chmod 755 'config'

echo "Ready: $H"
