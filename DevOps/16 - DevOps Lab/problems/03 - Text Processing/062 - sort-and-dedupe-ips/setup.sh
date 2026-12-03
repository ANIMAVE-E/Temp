#!/usr/bin/env bash
# Setup for DevOps Lab problem: Sort and Remove Duplicates
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'data'
mkdir -p "$(dirname 'data/ips.txt')"
base64 -d > 'data/ips.txt' <<'__B64__'
MTAuMC4wLjEyCjEwLjAuMC4yCjE5Mi4xNjguMS4xNQoxMC4wLjAuMTIKMTcyLjE2LjQuMjAKMTAu
MC4wLjIKMjAzLjAuMTEzLjkKMTkyLjE2OC4xLjE1CjEwLjAuMC4zMQo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'data/ips.txt'

# file dates (some tasks depend on them)
chmod 755 'data'

echo "Ready: $H"
