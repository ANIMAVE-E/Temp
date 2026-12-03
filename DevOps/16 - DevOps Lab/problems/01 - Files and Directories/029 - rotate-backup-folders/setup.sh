#!/usr/bin/env bash
# Setup for DevOps Lab problem: Rotate Numbered Backup Folders
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'data'
mkdir -p 'backups'
mkdir -p 'backups/backup.2'
mkdir -p 'backups/backup.1'
mkdir -p 'backups/backup.3'
mkdir -p "$(dirname 'data/table.csv')"
base64 -d > 'data/table.csv' <<'__B64__'
cm93cwo=
__B64__
mkdir -p "$(dirname 'data/MARK')"
base64 -d > 'data/MARK' <<'__B64__'
dG9kYXkK
__B64__
mkdir -p "$(dirname 'backups/backup.2/MARK')"
base64 -d > 'backups/backup.2/MARK' <<'__B64__'
Z2VuMgo=
__B64__
mkdir -p "$(dirname 'backups/backup.1/MARK')"
base64 -d > 'backups/backup.1/MARK' <<'__B64__'
Z2VuMQo=
__B64__
mkdir -p "$(dirname 'backups/backup.3/MARK')"
base64 -d > 'backups/backup.3/MARK' <<'__B64__'
Z2VuMwo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'data/table.csv'
chmod 644 'data/MARK'
chmod 644 'backups/backup.2/MARK'
chmod 644 'backups/backup.1/MARK'
chmod 644 'backups/backup.3/MARK'

# file dates (some tasks depend on them)
chmod 755 'backups/backup.3'
chmod 755 'backups/backup.1'
chmod 755 'backups/backup.2'
chmod 755 'backups'
chmod 755 'data'

echo "Ready: $H"
