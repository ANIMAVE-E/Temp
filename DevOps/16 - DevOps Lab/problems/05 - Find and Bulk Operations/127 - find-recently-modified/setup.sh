#!/usr/bin/env bash
# Setup for DevOps Lab problem: Find Files Changed in the Last 2 Days
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'reports'
mkdir -p "$(dirname 'reports/last-week.csv')"
: > 'reports/last-week.csv'
mkdir -p "$(dirname 'reports/today.csv')"
: > 'reports/today.csv'
mkdir -p "$(dirname 'reports/august.csv')"
: > 'reports/august.csv'
mkdir -p "$(dirname 'reports/yesterday.csv')"
: > 'reports/yesterday.csv'

# permissions (files first, then folders from deepest up)
chmod 644 'reports/last-week.csv'
chmod 644 'reports/today.csv'
chmod 644 'reports/august.csv'
chmod 644 'reports/yesterday.csv'

# file dates (some tasks depend on them)
touch -h -d @$((NOW - 432000)) 'reports/last-week.csv'
touch -h -d @$((NOW - 3456000)) 'reports/august.csv'
touch -h -d @$((NOW - 86400)) 'reports/yesterday.csv'
chmod 755 'reports'

echo "Ready: $H"
