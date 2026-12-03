#!/usr/bin/env bash
# Setup for DevOps Lab problem: Delete Files Listed in a Text File
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'uploads'
mkdir -p 'uploads/tmp'
mkdir -p 'uploads/user'
mkdir -p "$(dirname 'uploads/tmp/b.part')"
: > 'uploads/tmp/b.part'
mkdir -p "$(dirname 'uploads/tmp/a.part')"
: > 'uploads/tmp/a.part'
mkdir -p "$(dirname 'uploads/report.csv')"
: > 'uploads/report.csv'
mkdir -p "$(dirname 'uploads/user/old-avatar.png')"
: > 'uploads/user/old-avatar.png'
mkdir -p "$(dirname 'uploads/user/avatar.png')"
: > 'uploads/user/avatar.png'
mkdir -p "$(dirname 'to-delete.txt')"
base64 -d > 'to-delete.txt' <<'__B64__'
dXBsb2Fkcy90bXAvYS5wYXJ0CnVwbG9hZHMvdG1wL2IucGFydAp1cGxvYWRzL3VzZXIvb2xkLWF2
YXRhci5wbmcK
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'uploads/tmp/b.part'
chmod 644 'uploads/tmp/a.part'
chmod 644 'uploads/report.csv'
chmod 644 'uploads/user/old-avatar.png'
chmod 644 'uploads/user/avatar.png'
chmod 644 'to-delete.txt'

# file dates (some tasks depend on them)
chmod 755 'uploads/user'
chmod 755 'uploads/tmp'
chmod 755 'uploads'

echo "Ready: $H"
