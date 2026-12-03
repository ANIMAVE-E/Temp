#!/usr/bin/env bash
# Setup for DevOps Lab problem: Archive the CSV Reports
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'reports'
mkdir -p "$(dirname 'reports/report-feb.csv')"
base64 -d > 'reports/report-feb.csv' <<'__B64__'
bW9udGgsdG90YWwKZmViLDEwMAo=
__B64__
mkdir -p "$(dirname 'reports/report-jan.csv')"
base64 -d > 'reports/report-jan.csv' <<'__B64__'
bW9udGgsdG90YWwKamFuLDEwMAo=
__B64__
mkdir -p "$(dirname 'reports/summary.txt')"
base64 -d > 'reports/summary.txt' <<'__B64__'
UTEgc3VtbWFyeTogYWxsIHJlcG9ydHMgZXhwb3J0ZWQuCg==
__B64__
mkdir -p "$(dirname 'reports/report-mar.csv')"
base64 -d > 'reports/report-mar.csv' <<'__B64__'
bW9udGgsdG90YWwKbWFyLDEwMAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'reports/report-feb.csv'
chmod 644 'reports/report-jan.csv'
chmod 644 'reports/summary.txt'
chmod 644 'reports/report-mar.csv'

# file dates (some tasks depend on them)
chmod 755 'reports'

echo "Ready: $H"
