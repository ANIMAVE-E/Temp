#!/usr/bin/env bash
# Setup for DevOps Lab problem: Convert Tabs to Commas
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'data'
mkdir -p "$(dirname 'data/report.tsv')"
base64 -d > 'data/report.tsv' <<'__B64__'
aG9zdAljcHUJbWVtCndlYi0xCTQyCTcxCndlYi0yCTM4CTY1Cndvcmtlci0xCTkxCTgwCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'data/report.tsv'

# file dates (some tasks depend on them)
chmod 755 'data'

echo "Ready: $H"
