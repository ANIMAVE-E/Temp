#!/usr/bin/env bash
# Setup for DevOps Lab problem: Copy a Config Template
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'templates'
mkdir -p "$(dirname 'templates/nginx.conf.example')"
base64 -d > 'templates/nginx.conf.example' <<'__B64__'
c2VydmVyIHsKICAgIGxpc3RlbiA4MDsKICAgIHNlcnZlcl9uYW1lIGV4YW1wbGUuY29tOwogICAg
cm9vdCAvdmFyL3d3dy9odG1sOwp9Cg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'templates/nginx.conf.example'

# file dates (some tasks depend on them)
chmod 755 'templates'

echo "Ready: $H"
