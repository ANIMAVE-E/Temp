#!/usr/bin/env bash
# Setup for DevOps Lab problem: Extract One File from an Archive
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'downloads'
mkdir -p "$(dirname 'downloads/release.tar.gz')"
base64 -d > 'downloads/release.tar.gz' <<'__B64__'
H4sIAKaeEWsAA+3WTQrCMBAF4K49RcR9TSZp4saFoEs3vUHV+gNqS6v3N1WLUhFRTBR936YlFCbw
MtMU6TpNyrQbOMQtE0UBF1oLc/W8CEQkuZLCkNJ23Sj7OYtcbqq2L3dJwZiPUt+oOOc/WW2dnYGn
8xecCPl7cZ1/kudOalQBa6Xu50+ymb+xS4w72U3Dn+ffaR+jL5csnS4zZo9A69NbAo/q/o9Hg+F4
FG5mDmo87H+hb/pfCvS/D/Epf6ZCCjla/+/U/T/NtvPVws0V8IX7nyHC/c+HRv72/x9Wr2+t8Xj+
UyN/koow/33Is2LX7/EeZj8AAAAAAAAAAAAAwO84AEwU7zIAKAAA
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'downloads/release.tar.gz'

# file dates (some tasks depend on them)
chmod 755 'downloads'

echo "Ready: $H"
