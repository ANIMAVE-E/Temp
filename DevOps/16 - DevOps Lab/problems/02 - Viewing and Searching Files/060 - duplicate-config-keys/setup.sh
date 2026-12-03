#!/usr/bin/env bash
# Setup for DevOps Lab problem: Find Config Keys Set Twice
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'etc'
mkdir -p "$(dirname 'etc/app.conf')"
base64 -d > 'etc/app.conf' <<'__B64__'
IyBhcHAuY29uZgpwb3J0PTgwODAKd29ya2Vycz00CmxvZ19sZXZlbD1pbmZvCgojIGFkZGVkIGR1
cmluZyB0aGUgaW5jaWRlbnQKd29ya2Vycz0xNgp0aW1lb3V0PTMwCiMgY29waWVkIGZyb20gc3Rh
Z2luZwpwb3J0PTkwOTAKY2FjaGU9cmVkaXMKbG9nX2xldmVsPWRlYnVnCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'etc/app.conf'

# file dates (some tasks depend on them)
chmod 755 'etc'

echo "Ready: $H"
