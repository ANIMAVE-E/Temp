#!/usr/bin/env bash
# Setup for DevOps Lab problem: Find Files Missing from a Backup
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'data'
mkdir -p 'backups'
mkdir -p 'data/2026'
mkdir -p "$(dirname 'data/users.csv')"
base64 -d > 'data/users.csv' <<'__B64__'
Ygo=
__B64__
mkdir -p "$(dirname 'data/orders.csv')"
base64 -d > 'data/orders.csv' <<'__B64__'
YQo=
__B64__
mkdir -p "$(dirname 'data/2026/oct.csv')"
base64 -d > 'data/2026/oct.csv' <<'__B64__'
ZAo=
__B64__
mkdir -p "$(dirname 'data/2026/sep.csv')"
base64 -d > 'data/2026/sep.csv' <<'__B64__'
Ywo=
__B64__
mkdir -p "$(dirname 'data/refunds.csv')"
base64 -d > 'data/refunds.csv' <<'__B64__'
ZQo=
__B64__
mkdir -p "$(dirname 'backups/data.tar.gz')"
base64 -d > 'backups/data.tar.gz' <<'__B64__'
H4sIALGeEWsAA+3WTQ6CMBCG4a49RU+g/aHT81RgraHg+QU2hI2JJAUj77Np0k0n+TLTaVKfbqos
M4ohKGNFnJHlXCgbvKm8jU7seC/RW6VD4bpmQ+5Tp/UeT/2iZsp/yG2Xr3V+lXljCliq6kP+bp2/
NSFGpU2ZctZOnv/9cnQFONLc/4+uKTkANvR/9BX9v4dE/5/a3P/OOCm4BH6//0XvHPvfHpb8c/ss
9ANsmP9ihfm/h5r5DwAAAAAAAAAA8Ffe6lPwpwAoAAA=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'data/users.csv'
chmod 644 'data/orders.csv'
chmod 644 'data/2026/oct.csv'
chmod 644 'data/2026/sep.csv'
chmod 644 'data/refunds.csv'
chmod 644 'backups/data.tar.gz'

# file dates (some tasks depend on them)
chmod 755 'data/2026'
chmod 755 'backups'
chmod 755 'data'

echo "Ready: $H"
