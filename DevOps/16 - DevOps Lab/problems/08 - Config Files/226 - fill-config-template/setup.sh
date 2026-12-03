#!/usr/bin/env bash
# Setup for DevOps Lab problem: Fill In a Config Template
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'config'
mkdir -p "$(dirname 'values.env')"
base64 -d > 'values.env' <<'__B64__'
REJfSE9TVD1kYi5pbnRlcm5hbApEQl9QT1JUPTU0MzIKQVBQX0VOVj1wcm9kdWN0aW9uCg==
__B64__
mkdir -p "$(dirname 'config/app.ini.tpl')"
base64 -d > 'config/app.ini.tpl' <<'__B64__'
W2RhdGFiYXNlXQpob3N0PSR7REJfSE9TVH0KcG9ydD0ke0RCX1BPUlR9CgpbYXBwXQplbnY9JHtB
UFBfRU5WfQp1cmw9aHR0cHM6Ly8ke0FQUF9FTlZ9LnNob3AuZXhhbXBsZQo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'values.env'
chmod 644 'config/app.ini.tpl'

# file dates (some tasks depend on them)
chmod 755 'config'

echo "Ready: $H"
