#!/usr/bin/env bash
# Setup for DevOps Lab problem: Find Configs That Mention a Host
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'configs'
mkdir -p 'configs/app'
mkdir -p 'configs/worker'
mkdir -p 'configs/legacy'
mkdir -p "$(dirname 'configs/worker/queue.ini')"
base64 -d > 'configs/worker/queue.ini' <<'__B64__'
YnJva2VyPXJhYmJpdC5pbnRlcm5hbAo=
__B64__
mkdir -p "$(dirname 'configs/worker/settings.ini')"
base64 -d > 'configs/worker/settings.ini' <<'__B64__'
W2RiXQp1cmw9cG9zdGdyZXM6Ly9kYi5pbnRlcm5hbC9hcHAK
__B64__
mkdir -p "$(dirname 'configs/README.md')"
base64 -d > 'configs/README.md' <<'__B64__'
Q29uZmlnIGZpbGVzIGZvciBldmVyeSBzZXJ2aWNlLgo=
__B64__
mkdir -p "$(dirname 'configs/app/database.yml')"
base64 -d > 'configs/app/database.yml' <<'__B64__'
aG9zdDogZGIuaW50ZXJuYWwKcG9ydDogNTQzMgo=
__B64__
mkdir -p "$(dirname 'configs/app/cache.yml')"
base64 -d > 'configs/app/cache.yml' <<'__B64__'
aG9zdDogcmVkaXMuaW50ZXJuYWwK
__B64__
mkdir -p "$(dirname 'configs/legacy/old.env')"
base64 -d > 'configs/legacy/old.env' <<'__B64__'
REFUQUJBU0VfSE9TVD1kYi5pbnRlcm5hbAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'configs/worker/queue.ini'
chmod 644 'configs/worker/settings.ini'
chmod 644 'configs/README.md'
chmod 644 'configs/app/database.yml'
chmod 644 'configs/app/cache.yml'
chmod 644 'configs/legacy/old.env'

# file dates (some tasks depend on them)
chmod 755 'configs/legacy'
chmod 755 'configs/worker'
chmod 755 'configs/app'
chmod 755 'configs'

echo "Ready: $H"
