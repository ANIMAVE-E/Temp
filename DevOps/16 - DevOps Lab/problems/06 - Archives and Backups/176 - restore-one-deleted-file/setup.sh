#!/usr/bin/env bash
# Setup for DevOps Lab problem: Restore One Deleted File
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'config'
mkdir -p 'backups'
mkdir -p "$(dirname 'config/db.yml')"
base64 -d > 'config/db.yml' <<'__B64__'
aG9zdDogbmV3LWRiCg==
__B64__
mkdir -p "$(dirname 'backups/config-2026-10-06.tar.gz')"
base64 -d > 'backups/config-2026-10-06.tar.gz' <<'__B64__'
H4sIAOmeEWsAA+3USwrCMBSF4YxdRTagJqZJirvpAx9QbWnrwN3bYqFUEJykVfy/SSAZ3AuHk6y8
Hs7HrQhJdby1Qmnndl6P50hoa1RktDe2v/f9s7RBtxrcmjappZxj1DfKnvknVbW5X4owM/qAXRS9
z1+baf5aWeeEVGHWmfrz/KuybvcyVrFaLb0KFjD0P0/D1f+D/tvX/htv6f8cTmXT9b8s8nWe8gMA
AAAAAAAAAAAAAPCbHrHuv38AKAAA
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'config/db.yml'
chmod 644 'backups/config-2026-10-06.tar.gz'

# file dates (some tasks depend on them)
chmod 755 'backups'
chmod 755 'config'

echo "Ready: $H"
