#!/usr/bin/env bash
# Setup for DevOps Lab problem: Make Every File Name Lowercase
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'assets'
mkdir -p "$(dirname 'assets/Logo.PNG')"
base64 -d > 'assets/Logo.PNG' <<'__B64__'
TG9nby5QTkcK
__B64__
mkdir -p "$(dirname 'assets/app.js')"
base64 -d > 'assets/app.js' <<'__B64__'
YXBwLmpzCg==
__B64__
mkdir -p "$(dirname 'assets/README.Md')"
base64 -d > 'assets/README.Md' <<'__B64__'
UkVBRE1FLk1kCg==
__B64__
mkdir -p "$(dirname 'assets/Hero-Banner.JPG')"
base64 -d > 'assets/Hero-Banner.JPG' <<'__B64__'
SGVyby1CYW5uZXIuSlBHCg==
__B64__
mkdir -p "$(dirname 'assets/Style.CSS')"
base64 -d > 'assets/Style.CSS' <<'__B64__'
U3R5bGUuQ1NTCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'assets/Logo.PNG'
chmod 644 'assets/app.js'
chmod 644 'assets/README.Md'
chmod 644 'assets/Hero-Banner.JPG'
chmod 644 'assets/Style.CSS'

# file dates (some tasks depend on them)
chmod 755 'assets'

echo "Ready: $H"
