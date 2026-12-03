#!/usr/bin/env bash
# Setup for DevOps Lab problem: Read a Compressed File Without Extracting
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'logs'
mkdir -p "$(dirname 'logs/app.log.gz')"
base64 -d > 'logs/app.log.gz' <<'__B64__'
H4sIAJyeEWsAA0XTO25EIQxA0X5WkSUMxuazoNemimb9kSIOqS7VEQL7+TzfP1/t9fw1Tvtpntbp
OJ2n63SftrcDsSEbs0EbtWEbt4EbOchx70oOcpCDHOQgBznIndzJ/T4DuZM7uZM7uZM7OclJTnLe
FyYnOclJTnKSi1zkIhe57ueRi1zkIhd5kAd5kAd5kMedC/IgD/IgT/IkT/IkT/Ikzzty5Eme5EVe
5EVe5EVe5EVed5rJi7zJm7zJm7zJm7zJm7zvovxvyvv1C968P8Z8AwAA
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'logs/app.log.gz'

# file dates (some tasks depend on them)
chmod 755 'logs'

echo "Ready: $H"
