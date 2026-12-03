#!/usr/bin/env bash
# Setup for DevOps Lab problem: Remove Broken Symlinks
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'links'
mkdir -p 'targets'
mkdir -p "$(dirname 'targets/a.conf')"
base64 -d > 'targets/a.conf' <<'__B64__'
YQo=
__B64__
mkdir -p "$(dirname 'targets/b.conf')"
base64 -d > 'targets/b.conf' <<'__B64__'
Ygo=
__B64__
mkdir -p "$(dirname 'links/old.conf')"
ln -sfn '../targets/old.conf' 'links/old.conf'
mkdir -p "$(dirname 'links/a.conf')"
ln -sfn '../targets/a.conf' 'links/a.conf'
mkdir -p "$(dirname 'links/b.conf')"
ln -sfn '../targets/b.conf' 'links/b.conf'
mkdir -p "$(dirname 'links/gone.conf')"
ln -sfn '../targets/gone.conf' 'links/gone.conf'

# permissions (files first, then folders from deepest up)
chmod 644 'targets/a.conf'
chmod 644 'targets/b.conf'

# file dates (some tasks depend on them)
chmod 755 'targets'
chmod 755 'links'

echo "Ready: $H"
