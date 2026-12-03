#!/usr/bin/env bash
# Setup for DevOps Lab problem: Move Old Reports into an Archive
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'reports'
mkdir -p "$(dirname 'reports/2026-07.csv')"
: > 'reports/2026-07.csv'
mkdir -p "$(dirname 'reports/2026-08.csv')"
: > 'reports/2026-08.csv'
mkdir -p "$(dirname 'reports/2026-10.csv')"
: > 'reports/2026-10.csv'
mkdir -p "$(dirname 'reports/2026-09-01.csv')"
: > 'reports/2026-09-01.csv'
mkdir -p "$(dirname 'reports/latest.csv')"
: > 'reports/latest.csv'

# permissions (files first, then folders from deepest up)
chmod 644 'reports/2026-07.csv'
chmod 644 'reports/2026-08.csv'
chmod 644 'reports/2026-10.csv'
chmod 644 'reports/2026-09-01.csv'
chmod 644 'reports/latest.csv'

# file dates (some tasks depend on them)
touch -h -d @$((NOW - 7776000)) 'reports/2026-07.csv'
touch -h -d @$((NOW - 5184000)) 'reports/2026-08.csv'
touch -h -d @$((NOW - 259200)) 'reports/2026-10.csv'
touch -h -d @$((NOW - 3024000)) 'reports/2026-09-01.csv'
chmod 755 'reports'

echo "Ready: $H"
