#!/usr/bin/env bash
# Setup for DevOps Lab problem: Find Malformed Config Lines
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'config'
mkdir -p "$(dirname 'config/settings.conf')"
base64 -d > 'config/settings.conf' <<'__B64__'
IyBzZXR0aW5ncwpwb3J0PTgwODAKd29ya2VycyA0Cgpsb2dfbGV2ZWw9aW5mbwo9YnJva2VuCnRp
bWVvdXQ9MzAKY2FjaGU6IHJlZGlzCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'config/settings.conf'

# file dates (some tasks depend on them)
chmod 755 'config'

echo "Ready: $H"
