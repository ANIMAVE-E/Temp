#!/usr/bin/env bash
# Setup for DevOps Lab problem: Bump the Config Version Number
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'config'
mkdir -p "$(dirname 'config/meta.conf')"
base64 -d > 'config/meta.conf' <<'__B64__'
b3duZXI9cGxhdGZvcm0KY29uZmlnX3ZlcnNpb249NDEKdXBkYXRlZF9ieT1jaQo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'config/meta.conf'

# file dates (some tasks depend on them)
chmod 755 'config'

echo "Ready: $H"
