#!/usr/bin/env bash
# Setup for DevOps Lab problem: Lock Down Every Private Key
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'certs'
mkdir -p 'certs/ca'
mkdir -p 'certs/web'
mkdir -p 'certs/api'
mkdir -p "$(dirname 'certs/web/tls.pem')"
base64 -d > 'certs/web/tls.pem' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'certs/web/README')"
base64 -d > 'certs/web/README' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'certs/ca/root.crt')"
base64 -d > 'certs/ca/root.crt' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'certs/ca/root.pem')"
base64 -d > 'certs/ca/root.pem' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'certs/api/server.key')"
base64 -d > 'certs/api/server.key' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'certs/api/server.crt')"
base64 -d > 'certs/api/server.crt' <<'__B64__'
eAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'certs/web/tls.pem'
chmod 644 'certs/web/README'
chmod 644 'certs/ca/root.crt'
chmod 644 'certs/ca/root.pem'
chmod 644 'certs/api/server.key'
chmod 644 'certs/api/server.crt'

# file dates (some tasks depend on them)
chmod 755 'certs/api'
chmod 755 'certs/web'
chmod 755 'certs/ca'
chmod 755 'certs'

echo "Ready: $H"
