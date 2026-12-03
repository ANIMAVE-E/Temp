#!/usr/bin/env bash
# Setup for DevOps Lab problem: Extract and Keep Permissions
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'downloads'
mkdir -p "$(dirname 'downloads/tools.tar.gz')"
base64 -d > 'downloads/tools.tar.gz' <<'__B64__'
H4sIAPSeEWsAA+3UQQrCMBCF4aw9RU5QZ0yTnEek4EJaaFLPb7QLsaC7tIr/twlkMwOPN3kYLmlv
qpIiem9EQ3Dinu+TUe+kdRpdaMt/1CDG+rprzaaUj6O1a4z6RvmRf+pOY5ebrr/WmHEPOJSM3+d/
eM1fVV00Vmoss/Tn+afd1htgS3P/x6lv0rnWjPn+f+p/u+i/OBX6v4aSPBcAAAAAAAAAAAAAAIAf
dwNIodlyACgAAA==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'downloads/tools.tar.gz'

# file dates (some tasks depend on them)
chmod 755 'downloads'

echo "Ready: $H"
